//! Manifest-only graph of local path dependencies ([pkg.manifest], [mod.cycles]).

use super::{parse_manifest, Manifest, ManifestError};
use std::collections::{BTreeMap, BTreeSet};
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
    /// Read `andlang.toml` from the given package directory and from reachable
    /// path dependencies. Relative paths are resolved against the declaring
    /// package's canonical directory. No module sources or implicit `std`
    /// dependency are loaded. Returns the first failure in manifest-order DFS.
    pub fn load(root: impl AsRef<Path>) -> Result<Self, DependencyError> {
        let root = canonicalize(root.as_ref())?;
        let mut stack = vec![Frame::load(root.clone())?];
        let mut active = BTreeSet::from([root.clone()]);
        let mut graph = Self { root, packages: BTreeMap::new(), order: Vec::new() };
        while let Some(frame) = stack.last_mut() {
            let Some(target) = frame.follow()? else {
                let Frame { root, package, .. } = stack.pop().expect("current frame");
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
            stack.push(Frame::load(target)?);
        }
        Ok(graph)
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
    /// Canonical directories in edge order, including the repeated start at the end.
    Cycle {
        chain: Vec<PathBuf>,
    },
}

impl DependencyError {
    fn io(path: &Path, error: io::Error) -> Self {
        Self::Io { path: path.to_owned(), error }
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
