# Notes: CycloneDX completeness claims backed by a Nix build (2026-11-21)

Status: **parked idea**. Not yet reflected in `../nix-maven-sbom-proposal.md`.
CycloneDX details below are from memory; check them against the current spec.

## Background from the same discussion
- **Flow of the Nix + Maven design:** Maven-Lockfile generates the lockfile (unsandboxed,
  trusted) → Nix reads it, one pinned fetch per artifact, builds with no network → SBOM
  is exported.
- **The Java part of the SBOM has the same content as the lockfile.** Nix does not
  discover Java dependencies. It checks the lockfile is sufficient to build, and adds
  what Maven can't see (JDK, native libraries, build tools).
- **Gains are at the edges** (plugins, toolchain, enforced completeness), not in the
  core list of jars. Go already closes most of these edges natively; Maven closes none.
- **Build graph:** nodes = derivations, arrows = inputs, leaves = pinned downloads.
  Known after evaluation, before building. The build's role is to validate the lockfile.

## SBOM structure
- CycloneDX and SPDX: flat component list **plus** a separate dependency graph
  (a graph, not a tree). CycloneDX nesting means "bundled inside", not "depends on".
- Generators often leave the graph empty or partial.
- Maven-Lockfile's default format is a nested tree and records which version won
  conflict resolution (`selectedVersion`, `included`).
- **The flat lockfile-to-Nix sketch loses the hierarchy:** all jars become siblings in
  one repository directory.

## Novel uses of CycloneDX (candidates)
1. **Justified completeness claims (preferred).** `compositions` lets a BOM declare parts
   complete / incomplete / unknown. Rarely set, never backed by evidence. Only assert
   "complete" when a sandboxed build has shown it. Study: how many published SBOMs make
   completeness claims (Maven Central SBOM dataset, arXiv 2501.13832), and are they true?
2. **Per-component origin + policies:** built from source / binary with matching
   rebuild / binary on trust, via `pedigree`, `evidence`, external attestations.
3. **Bundled code recorded with evidence:** detect libraries copied inside jars, record
   as nested components with `evidence`. Prior work on detection exists.
4. **Compare SBOMs across lifecycle stages** (source / build / runtime). Check overlap
   with sbom.exe from Baudry's group.
- Less promising: VEX from reachability (crowded); `formulation` vs SLSA (format comparison).
- No literature search done on any of these.

## What "complete" means
- In the spec it is only the producer's assertion. No evidence required.
- With a sandboxed build it becomes "complete, as enforced by a sandboxed build".
  Do **not** write "proven": it holds only for build inputs, only if the sandbox was on
  and unmodified, and assumes Nix is correct.
- Complete = nothing missing. It does not mean everything listed was used.
- Relative to the lockfile: sufficient, not necessarily benign.
- Pair the claim with a pointer to evidence (e.g. the build's provenance).

## Completeness and the graph
- Completeness is a claim about **one node's outgoing arrows**. An empty dependency list
  is ambiguous (none vs not recorded). Recalled spec convention: listed with an empty
  list = no dependencies; absent from the dependency section = unknown.
- Whole-graph completeness needs every reachable node complete. One unknown node makes
  everything above it uncertain.
- **The sandbox gives evidence about the set of nodes, not the arrows.** The build would
  succeed even if the recorded arrows between jars were wrong.
- **Nix leaves are not Java leaves.** Every jar is a leaf in the Nix graph (a pinned
  download), but most jars depend on other jars. A naive export would mark them all
  "complete, no dependencies", which is false.

| Part | Arrows come from | Completeness claim | Backed by |
|---|---|---|---|
| Nix-built components | Nix graph | Per node: complete | Each node's sandboxed build (cache-built nodes: trust the cache's builders) |
| Set of jars as a whole | n/a | Aggregate: complete | The project's sandboxed build |
| Arrows between jars | Lockfile tree | Unknown, or "as declared" | Maven metadata only |
| Contents of each jar | n/a | Unknown | Nothing |

## Merging the two sources
- **A. Merge at export (start here).** Nodes and hashes from the Nix graph, arrows
  between jars from the lockfile tree, joined on the SHA-256 checksum. Small amount of code.
- **B. Merge inside the Nix graph.** Each jar's node lists its dependency jars as inputs.
  No trust gain by itself (arrows still copied from the lockfile), but it gives a place
  for **per-jar checks** in a sandbox containing only the declared dependencies:
  - metadata check: does Maven resolve the jar's dependencies from that subset?
  - bytecode check: do the classes it references exist in its declared dependencies?
    (finds used-but-undeclared dependencies)
  These would back a per-jar "complete" claim. Related to Baudry's group's work on
  declared-but-unused dependencies; check what they cover for the undeclared case.
- **Complication:** Maven arrows are context-dependent (requested 1.0, resolved 2.0).
  Point at the version used; note the version requested.

## If picked up again
- Verify `compositions` values and the empty-list convention in the current CycloneDX spec.
- Literature search on completeness claims in SBOMs.
- Possible extra research question for the proposal: how often do published SBOMs claim
  completeness, and do the claims hold?
- Possible reframing of the main deliverable: SBOMs whose completeness claims are backed
  by the build.
