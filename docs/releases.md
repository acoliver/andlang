# Compiler downloads

The default branch builds at 04:13 UTC. The version comes from
compiler/andlang.toml. PR and manual runs only stage Actions artifacts.
Scheduled and tagged builds also stop after verification by default.
Leave the repository variable `ANDLANG_RELEASES_ENABLED` unset under
[the current sharing policy](roadmap/post-0.1.md). Enabling publication
requires a separate decision. GitHub prereleases are public.

When enabled with `ANDLANG_RELEASES_ENABLED=true`, the
[nightly index](https://github.com/acoliver/andlang/releases/tag/nightly)
links to the last verified nightly. When both commits are unchanged,
the schedule verifies packages again and skips publication. Replaying an older run preserves
its UTC creation time and cannot replace a newer index entry. Before
advancing the index the publisher verifies the resolved tag, release
state, exact set of assets and their downloaded bytes.

The [release workflow](../.github/workflows/release.yml) pins the build
driver and reusable workflow to one reviewed andlang-build commit.
Change both references together. The source of the compiler, seed,
runtime and standard library is the exact event commit. The seed builds
the Andlang compiler, which builds the tools. The installed tools then
rebuild the locked compiler workspace, driver and dispatcher twice
with separate caches. Each host compares emitted C against stage3 built
directly by stage2 outside the driver. It then runs a program
using the unpacked tools from outside the checkout.

## Release procedure

1. Set the package version in compiler/andlang.toml on the branch to
   release. Use **Release → Run workflow** on that branch for a dry run.
   Inspect verified-release for all three archives and SHA256SUMS.
2. Push a tag such as `v0.9.0` or `v0.9.0-rc.1` at the tested commit.
   The numeric part must match the manifest. Any branch containing this
   workflow can release. No tag or publish step runs on PRs or dry runs.
3. Retry failed jobs for transient errors. Publication needs the entire
   tested set. A failed platform leaves the last good nightly linked.
   Releases with different hashes cannot replace an existing release.
   Inspect partial drafts before retrying. Cut a new tag for a source fix.

## Use a package

Compare the downloaded archive's SHA-256 against SHA256SUMS with
`sha256sum` on Linux x86-64, `shasum -a 256` on macOS arm64 or
`Get-FileHash -Algorithm SHA256` on Windows x64. Unpack the whole tree
and add bin to PATH. Keep lib alongside it. Install cc and a linker on
Unix or MinGW-w64 GCC on Windows. Run `andlang --version` and compare
the compiler revision to README.txt. From an Andlang package directory
run `andlang build --release` or `andlang run`.
