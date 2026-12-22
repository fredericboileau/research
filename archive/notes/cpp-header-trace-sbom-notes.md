# Project idea: SBOMs for C/C++ from compiler header traces in Nix builds (2026-11-21)

Status: **candidate project**, alternative to `../nix-maven-sbom-proposal.md`. No pilot run yet.
Papers for this idea: `../papers/7-cpp-build-tracing/`.

## The idea in one paragraph

For a C or C++ package built with Nix, ask the compiler which header files it read during
the real build. Every header's path under `/nix/store` identifies the Nix package it came
from, and Nix records that package's version, source URL, hash and patches. Repeat for
each package reached, using its own traced build. The result is an SBOM of the packages
whose code a binary was built from, with dependency arrows, each component resolved to
its upstream source.

## Why it is needed: Nix's two lists are both wrong for C/C++

| List | Misses components? | Over-reports? |
|---|---|---|
| Nix run-time dependencies | Yes: static and header-only code | No |
| Header trace (this idea) | No, apart from known exceptions | A little |
| Nix build inputs | No | A lot: compilers, test tools, unused libraries |

- Nix finds run-time dependencies by scanning outputs for store paths. A statically
  linked or header-only library is compiled into the binary and leaves no path.
- The build-input list contains everything declared, used or not.
- Claim to test: the header trace is as safe as the build-input list and much shorter.

## Design

1. **Trace each package's build.** Build with Nix, compiler header reporting turned on.
   Output: every header read, including those reached through other headers.
2. **Map headers to packages.** The store path identifies the package output.
3. **Follow the arrows across packages.** Repeat with each dependency's own traced build
   until nothing new appears. This finds library B used only inside library A's sources.
4. **Write the SBOM.** Look up version, source URL, hash and patches per package. Record
   the arrows as the dependency graph.

Do not parse C++ files ourselves: includes depend on search paths, `#ifdef` and generated
headers. Only the compiler knows the result.

### Where each part is implemented

- **Nix language (a few lines):** override a package to add the reporting flags and to
  copy the compiler's report files into an extra output. Nix is not suited to parsing.
- **Shell inside the build:** collect the report files at the end of the build.
- **A separate analysis program (OCaml, chosen 2026-11-21 over Perl for robustness):** parse the reports, map store paths
  to packages, read derivation data from `nix derivation show` (JSON), compose the graph
  across packages, write CycloneDX. This is ordinary graph and JSON code, and a natural
  place to use OCaml.

## Decisions taken in the discussion

- **Headers only for the first version.** The linker report (static vs dynamic, archive
  members) is a later refinement needing one extra flag.
- **Over-reporting is acceptable.** Conservative is right for security use.
- **Copied (vendored) code is out of scope.** Attributed to the project that contains it.
  Cite file-matching detection work as complementary.
- **eBPF is out of scope.** Compiler reports need no root and run inside the sandbox.

## Known exceptions to "no misses"

- Compiler support libraries, linked without any header being read. List once as a
  fixed baseline.
- Code that calls a library through hand-written declarations, without its header. Rare.
- Libraries loaded by name at run time.
- Headers included with nothing used look the same as a used header-only library.
  Report as one category: "headers included, nothing linked".

## Validation (no eBPF)

- **Removal test (main):** remove a dependency marked unused, the build should still
  succeed; remove one marked used, it should fail. Compare outputs before and after,
  because a build can succeed by silently disabling a feature.
- **Binary check:** the binary's own list of dynamic libraries must match.
- **Manual inspection** of 20 to 30 packages.
- Optional: strace on a few builds outside the sandbox.

## Worked example: zlib.h to upstream (run 2026-11-21)

1. Header: `/nix/store/5q0g4w5b65dnrwr1adq72hzdq29yawsd-zlib-1.3.2-dev/include/zlib.h`
2. `nix-store --query --deriver` → `/nix/store/d3qk8r1c3nsh0cf6i6xx3a4r51f1ahpc-zlib-1.3.2.drv`
3. `nix derivation show` → pname zlib, version 1.3.2, src `zlib-1.3.2.tar.gz`, patches
   `export-variable.patch`, `mingw-shared.patch`, `cve-2026-85091.patch`
4. Source recipe → `https://github.com/madler/zlib/releases/download/v1.3.2/zlib-1.3.2.tar.gz`,
   `sha256-uzKaCizQJ00FUZ1hxmfAYuBpkNcuEl7i36jeZPARnRY=`

Notes: recipe fields are under `structuredAttrs` in the JSON, not `env`. The deriver
lookup worked for a path fetched from the binary cache. The CVE-named patch shows a
version-only scanner would report an already-fixed vulnerability.

## Precondition and reach

- The whole build must run under Nix so every header is a store path. True for all of
  nixpkgs, which is the corpus.
- Gives nothing to teams that do not build with Nix. State as a limitation.
- In an unsandboxed Nix shell, any non-store path in the trace marks an undeclared
  dependency (a side benefit).
- The chain ends at Nix's prebuilt bootstrap binaries.

## Prior work (searched 2026-11-21, about ten searches, not systematic)

- **build-observer (sbom.observer):** closest. eBPF trace of files opened and executed,
  attributed to Debian/RPM packages, SBOM with dependency tree. Open source. Presented
  at the KTH CHAINS workshop, April 2025 (slides in the papers folder). No Nix.
  Unclear whether its transitive dependencies come from traced builds or package metadata.
- **Bomfather (arXiv 2503.02097):** eBPF tracing and file hashes. One build evaluated,
  no package attribution, no headers or static linking.
- **OmniBOR / bomsh (arXiv 2402.08980):** file-level input graph per build output.
- **CCScanner (arXiv 2209.02575):** dependencies from build scripts, no tracing.
- **Debian `Static-Built-Using`:** manual declarations of embedded packages.
- **waybill (Kusari), PR #1452 merged 2026-11-11:** Nix SBOM mode separating run-time
  from build-only. States "Statically linked C libraries are not detected". Handles Go,
  Rust, Haskell by metadata. Reports 1,301 scanner findings on the full build list vs
  350 on the run-time list, over five packages. Has a separate experimental eBPF trace.
- **SBOM accuracy studies** (arXiv 2607.04614, 2402.11151, Yu et al. DSN 2024): ground
  truth for Java, Python, JavaScript, Rust. None for C/C++.
- **nix-check-deps:** finds unused build inputs from declared data, no tracing.

**Position:** the mechanism is not new as a tool. Not found: applied to Nix, composed
across packages, or measured at scale. Overlap is acceptable. Contribution = the first
large measurement on nixpkgs C/C++ packages of what Nix's two lists get wrong, with a
method needing no root and resolving every component to source. build-observer is a
possible baseline. Two active projects are close, so time matters.

## What the thesis would report

1. Size of the gap: components missed by the run-time list, over-reporting of the build list.
2. Classification of how each dependency enters (later, with the linker report).
3. Security consequence: known vulnerabilities in code the run-time list misses, and
   reported ones already patched in nixpkgs.
4. Validation results.

Main risk: if most packages link dynamically and the gap is small, the thesis is thin.

## Compared with the Maven proposal

| | Maven + Nix | C++ + Nix |
|---|---|---|
| Getting projects to build | Hard, wrap each project | Easy, nixpkgs has them |
| Ground truth | Clear (resolved classpath) | Must be defined and defended |
| What Nix contributes | Modest | Substantial |
| Fit with Baudry | Direct | Outside his Java line |

Supervisor: ask Baudry (topic is SBOM accuracy), or someone in build systems or embedded
software. Skills needed: build stages, static vs dynamic linking, archives, header-only
libraries, a few inspection tools. Two to four weeks alongside the pilot.

## Next steps

- [ ] Read build-observer's source and waybill PR #1452 in full.
- [ ] Verify the exact compiler flags and how to inject them through Nix's compiler wrapper.
- [ ] Pilot on about ten nixpkgs packages: headers only, map to packages, compare the three lists.
- [ ] Check that tracing one package at a time reuses cached dependencies.
- [ ] Decide after the pilot whether to rewrite the proposal around this idea.
- [ ] Systematic literature search (Google Scholar, ACM, IEEE).
