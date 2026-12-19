//! Package manifests, path dependencies, and same-package module imports.

mod bundled;
mod deps;
mod graph;
mod manifest;

use crate::source::SourceFile;
pub use deps::{DependencyError, DependencyGraph, PackageNode};
pub use graph::{Module, ModuleGraph, ModuleImport};
pub use manifest::{
    parse_manifest, Manifest, ManifestError, PackageKind, PackageMetadata, PathDependency, ProviderDependency,
};

use std::collections::{btree_map::Entry, BTreeMap};
use std::error::Error;
use std::ffi::OsStr;
use std::fmt;
use std::fs;
use std::io;
use std::path::{Path, PathBuf};

/// Module sources for one package. The case-sensitive dotted name is the
/// package-local file identity; each successful load is retained until drop.
///
/// Symlinks below the canonical package root are rejected. Like ordinary
/// compiler file I/O, this assumes the tree is not being replaced during a
/// lookup; it is not a sandbox for concurrently modified trees.
pub struct PackageSources {
    /// The package root, or None for a standalone file, which has no other
    /// modules of its own.
    root: Option<PathBuf>,
    loaded: BTreeMap<String, SourceFile>,
}

impl PackageSources {
    /// Open an explicit package root with a real `src/` directory. Does not
    /// read a manifest, discover modules, or require either entry point.
    pub fn new(package_root: impl AsRef<Path>) -> Result<Self, LoadError> {
        let root = package_root.as_ref();
        let root = fs::canonicalize(root).map_err(|error| LoadError::io(root, error))?;
        source_directory(&root)?;
        Ok(Self { root: Some(root), loaded: BTreeMap::new() })
    }

    /// A standalone source file as module `name`. It can import standard
    /// library modules, but no other modules of its own package.
    pub fn standalone(name: &str, file: SourceFile) -> Self {
        Self { root: None, loaded: BTreeMap::from([(name.to_owned(), file)]) }
    }

    /// Load one module by its name relative to `src/`: `main`, `lib`, or e.g.
    /// `json.parser`. Pass decoded identifier segments (without raw `r#`
    /// markers) joined by dots and omit the `self.` import prefix. The source
    /// retains its original text and a package-relative display path.
    pub fn load(&mut self, module: &str) -> Result<&SourceFile, LoadError> {
        match self.loaded.entry(module.to_owned()) {
            Entry::Occupied(entry) => Ok(entry.into_mut()),
            Entry::Vacant(entry) => {
                let root = self.root.as_deref().ok_or(LoadError::Standalone)?;
                Ok(entry.insert(read_source(root, module)?))
            }
        }
    }

    /// Transfer a source to a graph, preserving a preloaded buffer if present.
    fn take(&mut self, module: &str) -> Result<SourceFile, LoadError> {
        match self.loaded.remove(module) {
            Some(source) => Ok(source),
            None => read_source(self.root()?, module),
        }
    }

    fn root(&self) -> Result<&Path, LoadError> {
        self.root.as_deref().ok_or(LoadError::Standalone)
    }

    /// Whether this is a standalone file rather than a package.
    pub fn is_standalone(&self) -> bool {
        self.root.is_none()
    }

    /// Look up an already loaded source, without I/O.
    pub fn get(&self, module: &str) -> Option<&SourceFile> {
        self.loaded.get(module)
    }

    /// Iterate over successfully loaded sources in dotted-name order, regardless
    /// of request or filesystem enumeration order. Does not perform I/O.
    pub fn iter(&self) -> impl Iterator<Item = (&str, &SourceFile)> {
        self.loaded.iter().map(|(name, source)| (name.as_str(), source))
    }
}

#[derive(Debug)]
pub enum LoadError {
    InvalidModulePath(String),
    /// A standalone file imported a module of its own package.
    Standalone,
    Io {
        path: PathBuf,
        error: io::Error,
    },
    Symlink(PathBuf),
    NotFile(PathBuf),
    /// `offset` is the byte index at which valid UTF-8 ends.
    NotUtf8 {
        path: PathBuf,
        offset: usize,
    },
}

impl LoadError {
    fn io(path: &Path, error: io::Error) -> Self {
        Self::Io { path: path.to_owned(), error }
    }
}

impl fmt::Display for LoadError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidModulePath(module) => write!(f, "invalid module path {module:?}"),
            Self::Standalone => {
                f.write_str("a standalone file has no other modules; put it in a package with `andlang.toml`")
            }
            Self::Io { path, error } => write!(f, "cannot access {}: {error}", path.display()),
            Self::Symlink(path) => {
                write!(f, "symbolic links are not allowed in module paths: {}", path.display())
            }
            Self::NotFile(path) => write!(f, "module source is not a regular file: {}", path.display()),
            Self::NotUtf8 { path, offset } => write!(f, "{} is not UTF-8 at byte {offset}", path.display()),
        }
    }
}

impl Error for LoadError {
    fn source(&self) -> Option<&(dyn Error + 'static)> {
        match self {
            Self::Io { error, .. } => Some(error),
            _ => None,
        }
    }
}

fn is_name_segment(segment: &str) -> bool {
    let mut bytes = segment.bytes();
    // Core identifiers ([lex.ident]); keywords may be written as raw identifiers.
    segment != "_"
        && bytes.next().is_some_and(|b| b.is_ascii_alphabetic() || b == b'_')
        && bytes.all(|b| b.is_ascii_alphanumeric() || b == b'_')
}

fn read_source(root: &Path, module: &str) -> Result<SourceFile, LoadError> {
    if !module.split('.').all(is_name_segment) {
        return Err(LoadError::InvalidModulePath(module.into()));
    }
    // Recheck the canonical anchor as well as src on uncached loads, in case
    // either was replaced with a link between requests.
    if fs::canonicalize(root).map_err(|error| LoadError::io(root, error))? != root {
        return Err(LoadError::Symlink(root.to_owned()));
    }
    let mut dir = source_directory(root)?;
    let relative = format!("{}.and", module.replace('.', "/"));
    let mut parts = Path::new(&relative).iter();
    let file = parts.next_back().expect("validated module has a file name");
    for part in parts {
        let (path, ty) = exact_entry(&dir, part)?;
        require_directory(&path, ty)?;
        dir = path;
    }
    let (path, ty) = exact_entry(&dir, file)?;
    if !ty.is_file() {
        return Err(LoadError::NotFile(path));
    }
    let bytes = fs::read(&path).map_err(|error| LoadError::io(&path, error))?;
    let text = String::from_utf8(bytes)
        .map_err(|e| LoadError::NotUtf8 { path, offset: e.utf8_error().valid_up_to() })?;
    Ok(SourceFile::new(format!("src/{relative}"), text))
}

fn source_directory(root: &Path) -> Result<PathBuf, LoadError> {
    let path = root.join("src");
    let ty = fs::symlink_metadata(&path).map_err(|error| LoadError::io(&path, error))?.file_type();
    require_directory(&path, reject_symlink(&path, ty)?)?;
    Ok(path)
}

fn exact_entry(dir: &Path, name: &OsStr) -> Result<(PathBuf, fs::FileType), LoadError> {
    // Inspect only this directory's immediate entries to enforce exact spelling,
    // even on case-insensitive filesystems. Never descend into unrelated entries.
    let path = dir.join(name);
    for entry in fs::read_dir(dir).map_err(|error| LoadError::io(dir, error))? {
        let entry = entry.map_err(|error| LoadError::io(dir, error))?;
        if entry.file_name() == name {
            let ty = entry.file_type().map_err(|error| LoadError::io(&path, error))?;
            let ty = reject_symlink(&path, ty)?;
            return Ok((path, ty));
        }
    }
    Err(LoadError::io(&path, io::ErrorKind::NotFound.into()))
}

fn reject_symlink(path: &Path, ty: fs::FileType) -> Result<fs::FileType, LoadError> {
    if ty.is_symlink() {
        Err(LoadError::Symlink(path.to_owned()))
    } else {
        Ok(ty)
    }
}

fn require_directory(path: &Path, ty: fs::FileType) -> Result<(), LoadError> {
    if ty.is_dir() {
        Ok(())
    } else {
        Err(LoadError::io(path, io::ErrorKind::NotADirectory.into()))
    }
}
