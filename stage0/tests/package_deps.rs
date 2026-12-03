//! Filesystem contracts for the manifest-only package dependency graph.

use stage0::cfg::Config;
use stage0::package::{DependencyError, DependencyGraph, ModuleGraph};
use stage0::source::{ModuleId, PackageId};
use std::fs;
use std::io::ErrorKind;
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicUsize, Ordering};

struct Fixture(PathBuf);

impl Fixture {
    fn new() -> Self {
        static NEXT: AtomicUsize = AtomicUsize::new(0);
        let base = Path::new(env!("CARGO_TARGET_TMPDIR"));
        fs::create_dir_all(base).unwrap();
        loop {
            let n = NEXT.fetch_add(1, Ordering::Relaxed);
            let root = base.join(format!("package-deps-{}-{n}", std::process::id()));
            match fs::create_dir(&root) {
                Ok(()) => return Self(root),
                Err(e) if e.kind() == ErrorKind::AlreadyExists => continue,
                Err(e) => panic!("cannot create fixture directory: {e}"),
            }
        }
    }

    fn write(&self, path: impl AsRef<Path>, content: impl AsRef<[u8]>) {
        let path = self.0.join(path);
        fs::create_dir_all(path.parent().unwrap()).unwrap();
        fs::write(path, content).unwrap();
    }

    fn package(&self, dir: &str, name: &str, deps: &[(&str, &str)]) {
        let mut text = format!("[package]\nname = {name:?}\nversion = \"1.0.0\"\nedition = \"2027\"\n");
        if !deps.is_empty() {
            text.push_str("[dependencies]\n");
            for (alias, path) in deps {
                text.push_str(&format!("{alias} = {{ path = {path:?} }}\n"));
            }
        }
        self.write(Path::new(dir).join("andlang.toml"), text);
    }

    fn canonical(&self, dir: &str) -> PathBuf {
        self.0.join(dir).canonicalize().unwrap()
    }
}

impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

#[test]
fn diamond_deduplicates_paths_but_not_names_and_keeps_aliases_local() {
    let f = Fixture::new();
    f.package("app", "app", &[("z_branch", "../left"), ("a_branch", "../right"), ("other", "../other")]);
    f.package("left", "branch", &[("shared", "../common"), ("alternate", "../left/../common")]);
    f.package("right", "branch", &[("shared", "../common/.")]);
    f.package("common", "common", &[]);
    f.package("other", "common", &[("shared", "../right")]);
    f.write("unreachable/andlang.toml", "not a manifest");

    let [app, left, right, common, other] =
        ["app", "left", "right", "common", "other"].map(|path| f.canonical(path));
    let graph = DependencyGraph::load(f.0.join("app/../app")).unwrap();
    assert_eq!(graph.root(), app);
    assert_eq!(graph.iter().count(), 5);
    let root = graph.get(&app).unwrap();
    assert_eq!(root.manifest.package.name, "app");
    assert_eq!(root.dependencies.len(), 3);
    assert_eq!(root.dependencies["z_branch"], left);
    assert_eq!(root.dependencies["a_branch"], right);
    assert_eq!(root.dependencies["other"], other);
    assert!(!root.dependencies.contains_key("shared"));

    let left_deps = &graph.get(&left).unwrap().dependencies;
    assert_eq!(left_deps["shared"], common);
    assert_eq!(left_deps["alternate"], common);
    assert_eq!(graph.get(&right).unwrap().dependencies["shared"], common);
    assert_eq!(graph.get(&other).unwrap().dependencies["shared"], right);
    assert_eq!(graph.get(&left).unwrap().manifest.package, graph.get(&right).unwrap().manifest.package);
    assert_eq!(graph.get(&common).unwrap().manifest.package, graph.get(&other).unwrap().manifest.package);
    assert_eq!(graph.dependency_order(), [common, left, right, other, app]);
}

#[cfg(unix)]
#[test]
fn symlink_and_absolute_paths_share_the_canonical_package() {
    use std::os::unix::fs::symlink;

    let f = Fixture::new();
    f.package(
        "app",
        "app",
        &[("linked", "../links/target"), ("absolute", f.canonical(".").join("real/dep").to_str().unwrap())],
    );
    f.package("real/dep", "target", &[("sibling", "../sibling")]);
    f.package("real/sibling", "sibling", &[]);
    fs::create_dir(f.0.join("links")).unwrap();
    symlink("../real/dep", f.0.join("links/target")).unwrap();
    symlink("app", f.0.join("root-link")).unwrap();

    let graph = DependencyGraph::load(f.0.join("root-link")).unwrap();
    let dep = f.canonical("real/dep");
    assert_eq!(graph.root(), f.canonical("app"));
    assert_eq!(graph.iter().count(), 3);
    assert_eq!(graph.get(graph.root()).unwrap().dependencies["linked"], dep);
    assert_eq!(graph.get(graph.root()).unwrap().dependencies["absolute"], dep);
    assert_eq!(graph.get(&dep).unwrap().dependencies["sibling"], f.canonical("real/sibling"));
}

#[test]
fn cycle_reports_e0304_with_only_the_closed_cycle() {
    let f = Fixture::new();
    f.package("app", "app", &[("first", "../a")]);
    f.package("a", "same_name", &[("next", "../b")]);
    f.package("b", "same_name", &[("back", "../b/../a")]);

    let error = DependencyGraph::load(f.0.join("app")).unwrap_err();
    let a = f.canonical("a");
    let b = f.canonical("b");
    assert_eq!(error.code(), Some("E0304"));
    assert_eq!(
        error.to_string(),
        format!(
            "error[E0304]: cyclic package dependency: {} -> {} -> {}",
            a.display(),
            b.display(),
            a.display()
        )
    );
    assert!(matches!(error, DependencyError::Cycle { chain } if chain == [a.clone(), b, a]));
}

#[test]
fn a_self_dependency_is_a_cycle_even_under_a_different_alias() {
    let f = Fixture::new();
    f.package("app", "app", &[("again", ".")]);
    let app = f.canonical("app");
    let error = DependencyGraph::load(&app).unwrap_err();
    assert_eq!(error.code(), Some("E0304"));
    assert!(matches!(error, DependencyError::Cycle { chain } if chain == [app.clone(), app]));
}

#[test]
fn missing_and_malformed_transitive_manifests_are_not_cycles() {
    let f = Fixture::new();
    f.package("app", "app", &[("dep", "../dep")]);
    f.package("dep", "dep", &[("leaf", "../leaf")]);
    let root = f.0.join("app");
    assert!(matches!(DependencyGraph::load(&root).unwrap_err(), DependencyError::Io { path, error }
        if path == f.canonical("dep").join("../leaf") && error.kind() == ErrorKind::NotFound));
    fs::create_dir(f.0.join("leaf")).unwrap();
    let manifest = f.canonical("leaf").join("andlang.toml");
    assert!(matches!(DependencyGraph::load(&root).unwrap_err(), DependencyError::Io { path, error }
        if path == manifest && error.kind() == ErrorKind::NotFound));
    fs::create_dir(&manifest).unwrap();
    assert!(
        matches!(DependencyGraph::load(&root).unwrap_err(), DependencyError::NotFile(path) if path == manifest)
    );
    fs::remove_dir(&manifest).unwrap();
    f.write("leaf/andlang.toml", "[package]\nname = 7\n");
    let error = DependencyGraph::load(&root).unwrap_err();
    assert_eq!(error.code(), None);
    assert!(matches!(error, DependencyError::Manifest { path, error }
        if path == manifest && (error.line, error.column) == (2, 8)));
    f.write("leaf/andlang.toml", [0xff]);
    assert!(matches!(DependencyGraph::load(&root).unwrap_err(), DependencyError::Io { path, error }
        if path == manifest && error.kind() == ErrorKind::InvalidData));
}

#[test]
fn a_deep_chain_loads_on_a_small_stack() {
    const COUNT: usize = 512;
    let f = Fixture::new();
    for i in 0..COUNT - 1 {
        f.package(&format!("p{i}"), "same_name", &[("next", &format!("../p{}", i + 1))]);
    }
    f.package(&format!("p{}", COUNT - 1), "same_name", &[]);
    let root = f.0.join("p0");
    let graph = std::thread::Builder::new()
        .stack_size(128 * 1024)
        .spawn(move || DependencyGraph::load(root).unwrap())
        .unwrap()
        .join()
        .unwrap();
    assert_eq!(graph.iter().count(), COUNT);
    assert_eq!(graph.dependency_order().first().unwrap(), &f.canonical(&format!("p{}", COUNT - 1)));
    assert_eq!(graph.dependency_order().last().unwrap(), graph.root());
}

#[test]
fn a_same_package_module_cycle_is_legal() {
    let f = Fixture::new();
    f.package("app", "app", &[]);
    f.write("app/src/main.and", "import self.peer.{second}\npub fn first() {}\nfn main() {}\n");
    f.write("app/src/peer.and", "import self.main.{first}\npub fn second() {}\n");
    let packages = DependencyGraph::load(f.0.join("app")).unwrap();
    assert_eq!(packages.dependency_order(), [packages.root()]);

    let modules = ModuleGraph::load_with_dependencies(&packages, "main", Config::host(true)).unwrap();
    assert!(!modules.has_errors());
    let peer = ModuleId { package: PackageId::ROOT, name: "peer".into() };
    assert_eq!(modules.get(modules.entry()).unwrap().1.imports[0].target, peer);
    assert_eq!(&modules.get(&peer).unwrap().1.imports[0].target, modules.entry());
    assert!(modules.bind_imports().unwrap().diagnostics().values().all(|d| !d.has_errors()));
}
