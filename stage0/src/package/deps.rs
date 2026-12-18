//! Package dependency graph ([pkg.manifest], [mod.cycles]).

use super::{parse_manifest, Manifest, ManifestError, PackageKind};
use std::collections::{btree_map::Entry, BTreeMap, BTreeSet};
use std::error::Error;
use std::fmt;
use std::fs;
use std::io;
use std::path::{Path, PathBuf};

const MANIFEST: &str = "andlang.toml";

/// The reachable packages, identified by canonical directory paths rather
/// than manifest names or aliases. Same-package module imports are separate.
#[derive(Debug)]
pub struct DependencyGraph {
    root: PathBuf,
    packages: BTreeMap<PathBuf, PackageNode>,
    order: Vec<PathBuf>,
}

#[derive(Debug)]
pub struct PackageNode {
    pub manifest: Manifest,
    /// This manifest's direct aliases, each mapped to a canonical package directory.
    pub dependencies: BTreeMap<String, PathBuf>,
}

impl DependencyGraph {
    /// Load the graph without any generated package mappings.
    pub fn load(root: impl AsRef<Path>) -> Result<Self, DependencyError> {
        Self::load_with_package_dirs(root, &BTreeMap::new())
    }

    /// Load the root's ordinary path dependencies and explicitly mapped
    /// generated leaves. Ordinary paths are relative to the declaring package;
    /// mapped directories are relative to the process's working directory.
    /// Generator input paths and Cargo dependencies are never followed.
    /// No module sources or implicit `std` dependency are loaded.
    pub fn load_with_package_dirs(
        root: impl AsRef<Path>,
        package_dirs: &BTreeMap<String, PathBuf>,
    ) -> Result<Self, DependencyError> {
        let root = canonicalize(root.as_ref())?;
        let frame = Frame::load(root.clone())?;
        frame.validate_package_dirs(package_dirs)?;
        let mut stack = vec![frame];
        let mut active = BTreeSet::from([root.clone()]);
        let mut graph = Self { root, packages: BTreeMap::new(), order: Vec::new() };
        while let Some(frame) = stack.last_mut() {
            let Some(target) = frame.follow()? else {
                let mut frame = stack.pop().expect("current frame");
                if stack.is_empty() {
                    graph.attach_generated(&mut frame, package_dirs)?;
                }
                let Frame { root, package, .. } = frame;
                active.remove(&root);
                graph.order.push(root.clone());
                graph.packages.insert(root, package);
                continue;
            };
            if graph.packages.contains_key(&target) {
                continue;
            }
            if !active.insert(target.clone()) {
                return Err(cycle(&stack, target));
            }
            let child = Frame::load(target)?;
            child.reject_transitive_generate()?;
            stack.push(child);
        }
        Ok(graph)
    }

    /// Append generated leaves in declaration order after the ordinary DFS,
    /// reusing a node if an ordinary path or another mapping already reached it.
    fn attach_generated(
        &mut self,
        frame: &mut Frame,
        package_dirs: &BTreeMap<String, PathBuf>,
    ) -> Result<(), DependencyError> {
        for dep in frame.package.manifest.providers.iter().filter(|dep| dep.is_generate()) {
            let target = canonicalize(&package_dirs[&dep.name])?;
            if target == frame.root {
                return Err(cycle(std::slice::from_ref(frame), target));
            }
            match self.packages.entry(target.clone()) {
                Entry::Occupied(entry) => validate_generated(&target, &dep.name, &entry.get().manifest)?,
                Entry::Vacant(entry) => {
                    let leaf = Frame::load(target.clone())?.package;
                    validate_generated(&target, &dep.name, &leaf.manifest)?;
                    entry.insert(leaf);
                    self.order.push(target.clone());
                }
            }
            frame.package.dependencies.insert(dep.name.clone(), target);
        }
        Ok(())
    }

    pub fn root(&self) -> &Path {
        &self.root
    }

    /// Look up a canonical package directory without filesystem I/O.
    pub fn get(&self, root: &Path) -> Option<&PackageNode> {
        self.packages.get(root)
    }

    /// Iterate in canonical path order, not discovery or filesystem order.
    pub fn iter(&self) -> impl Iterator<Item = (&Path, &PackageNode)> {
        self.packages.iter().map(|(path, node)| (path.as_path(), node))
    }

    /// Deterministic DFS postorder: each dependency precedes all of its dependents.
    pub fn dependency_order(&self) -> &[PathBuf] {
        &self.order
    }
}

// Active packages live on the DFS stack; only finished packages are published
// to the graph. Revisiting a finished package (e.g. a diamond) is not a cycle.
struct Frame {
    root: PathBuf,
    package: PackageNode,
    next: usize,
}

impl Frame {
    fn load(root: PathBuf) -> Result<Self, DependencyError> {
        let path = root.join(MANIFEST);
        let metadata = fs::metadata(&path).map_err(|error| DependencyError::io(&path, error))?;
        if !metadata.is_file() {
            return Err(DependencyError::NotFile(path));
        }
        let text = fs::read_to_string(&path).map_err(|error| DependencyError::io(&path, error))?;
        let manifest = parse_manifest(&text).map_err(|error| DependencyError::Manifest { path, error })?;
        Ok(Self { root, package: PackageNode { manifest, dependencies: BTreeMap::new() }, next: 0 })
    }

    fn validate_package_dirs(&self, package_dirs: &BTreeMap<String, PathBuf>) -> Result<(), DependencyError> {
        let aliases: BTreeSet<_> = self
            .package
            .manifest
            .providers
            .iter()
            .filter(|dep| dep.is_generate())
            .map(|dep| dep.name.as_str())
            .collect();
        for alias in package_dirs.keys() {
            if !aliases.contains(alias.as_str()) {
                return Err(DependencyError::resolution(
                    &self.root,
                    format!("`--package-dir` alias `{alias}` is not a root generate dependency"),
                ));
            }
        }
        for alias in aliases {
            if !package_dirs.contains_key(alias) {
                return Err(DependencyError::resolution(
                    &self.root,
                    format!("missing `--package-dir` mapping for generate dependency `{alias}`"),
                ));
            }
        }
        Ok(())
    }

    fn reject_transitive_generate(&self) -> Result<(), DependencyError> {
        if let Some(dep) = self.package.manifest.providers.iter().find(|dep| dep.is_generate()) {
            return Err(DependencyError::resolution(
                &self.root,
                format!("transitive generate dependencies are not supported (`{}`)", dep.name),
            ));
        }
        Ok(())
    }

    fn follow(&mut self) -> Result<Option<PathBuf>, DependencyError> {
        let Some(dependency) = self.package.manifest.dependencies.get(self.next) else {
            return Ok(None);
        };
        self.next += 1;
        let target = canonicalize(&self.root.join(&dependency.path))?;
        self.package.dependencies.insert(dependency.name.clone(), target.clone());
        Ok(Some(target))
    }
}

fn validate_generated(root: &Path, alias: &str, manifest: &Manifest) -> Result<(), DependencyError> {
    if !manifest.dependencies.is_empty() || !manifest.providers.is_empty() {
        return Err(DependencyError::resolution(
            root,
            format!("generated dependency `{alias}` must be a leaf package"),
        ));
    }
    let has_binary = match &manifest.package.kind {
        Some(kinds) => kinds.contains(&PackageKind::Binary),
        None => root.join("src/main.and").is_file(),
    };
    if has_binary || !root.join("src/lib.and").is_file() {
        return Err(DependencyError::resolution(
            root,
            format!("generated dependency `{alias}` must be a library package with `src/lib.and`"),
        ));
    }
    Ok(())
}

fn canonicalize(path: &Path) -> Result<PathBuf, DependencyError> {
    fs::canonicalize(path).map_err(|error| DependencyError::io(path, error))
}

fn cycle(stack: &[Frame], target: PathBuf) -> DependencyError {
    let chain = stack
        .iter()
        .skip_while(|frame| frame.root != target)
        .map(|frame| frame.root.clone())
        .chain(std::iter::once(target.clone()))
        .collect();
    DependencyError::Cycle { chain }
}

#[derive(Debug)]
pub enum DependencyError {
    Io {
        path: PathBuf,
        error: io::Error,
    },
    NotFile(PathBuf),
    Manifest {
        path: PathBuf,
        error: ManifestError,
    },
    Resolution {
        path: PathBuf,
        message: String,
    },
    /// Canonical directories in edge order, including the repeated start at the end.
    Cycle {
        chain: Vec<PathBuf>,
    },
}

impl DependencyError {
    fn io(path: &Path, error: io::Error) -> Self {
        Self::Io { path: path.to_owned(), error }
    }

    fn resolution(root: &Path, message: String) -> Self {
        Self::Resolution { path: root.join(MANIFEST), message }
    }

    pub fn code(&self) -> Option<&'static str> {
        match self {
            Self::Cycle { .. } => Some("E0304"),
            _ => None,
        }
    }
}

impl fmt::Display for DependencyError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Io { path, error } => write!(f, "cannot access {}: {error}", path.display()),
            Self::NotFile(path) => write!(f, "package manifest is not a regular file: {}", path.display()),
            Self::Manifest { path, error } => write!(f, "{}:{error}", path.display()),
            Self::Resolution { path, message } => write!(f, "{}: {message}", path.display()),
            Self::Cycle { chain } => {
                write!(f, "error[{}]: cyclic package dependency: ", self.code().expect("cycle code"))?;
                for (i, path) in chain.iter().enumerate() {
                    if i > 0 {
                        f.write_str(" -> ")?;
                    }
                    write!(f, "{}", path.display())?;
                }
                Ok(())
            }
        }
    }
}

impl Error for DependencyError {
    fn source(&self) -> Option<&(dyn Error + 'static)> {
        match self {
            Self::Io { error, .. } => Some(error),
            Self::Manifest { error, .. } => Some(error),
            _ => None,
        }
    }
}
