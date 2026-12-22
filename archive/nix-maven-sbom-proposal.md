# Project proposal: build-verified SBOMs for Maven projects with Nix

Draft of 2026-11-21. Intended as a master's research project, with Benoit Baudry
(Université de Montréal, DIRO) as the supervisor to approach.

## Summary

Java SBOM generators run beside the build and report what they believe it used. Nothing
checks that report, and published comparisons show the generators disagree with each
other. This project works in three steps. First, Maven-Lockfile generates a lockfile for
the project in an ordinary Maven run with network access. Second, Nix reads that lockfile
as an input, fetches every listed artifact separately, pinned by its checksum, and builds
the project in a sandbox with no network access. Third, the SBOM is exported from the
resulting Nix build graph. Because the sandboxed build can only use what the lockfile
declared, a successful build is evidence that the lockfile, and so the SBOM, is complete.

The Java part of the SBOM therefore has the same content as the lockfile. What the Nix
step adds is the check that this content is sufficient to build the project, plus the
components outside Maven's view (the JDK, native libraries, build tools).

The project measures three things on a few hundred real Maven projects: how often such a
build succeeds, how the resulting SBOM compares with existing generators, and what it
contains that they omit (build plugins, the JDK, native libraries).

The claim under test is not "a more accurate list of jars". It is "an SBOM of everything
the build touched, checked by the build itself".

## Problem

1. **Maven SBOMs are unchecked.** Balliu et al. [1] compared six SBOM generators on 26
   Java projects and found they produce different results for the same project.
2. **Maven's build-time inputs are mostly invisible.** Maven downloads prebuilt jars for
   dependencies and for build plugins, has no native lockfile, and fetches missing
   artifacts during the build. Plugins run arbitrary code on the build machine, yet the
   common SBOM generators list project dependencies, not plugins (to verify).
3. **Nix does not solve this today.** nixpkgs fetches a Maven project's dependencies as a
   single fixed-output derivation pinned by one hash (`mvnHash`), so Nix SBOM tools see
   one opaque blob. bombon can list vendored dependencies for Rust, npm, pnpm and Go, but
   has no Maven support (checked 2026-11-20, see `notes/discussion-notes.md`).

## Related work

- **Java SBOM accuracy:** Balliu et al., six generators on 26 projects [1]. A dataset of
  SBOMs published on Maven Central [2].
- **Lockfiles:** a study of lockfile design across seven package managers, which covers
  Gradle but not Maven [3]. Maven-Lockfile adds lockfiles to Maven and records each
  artifact's URL and SHA-256 checksum, including plugins, parent POMs and BOMs [4].
- **Lockfiles and SBOM accuracy:** a study of 2,414 repositories finds that lockfiles with
  strong package managers lead to accurate SBOMs [5]. This project must go beyond
  confirming that for Java.
- **Reproducible builds:** causes of unreproducible Maven Central releases, and a tool
  that raises rebuild success from 9.48% to 26.89% on 12,283 unreproducible artifacts [6].
  Nix reproducibility at scale [7].
- **Nix SBOM tools:** sbomnix, bombon, genealogos. Known gaps are discussed in the
  "Nix State of the SBOM" blog post and thread [8] and a FOSDEM 2026 talk [9].
- **Earlier Maven-to-Nix tools:** mvn2nix and similar. Their current state is to be checked.

## Research questions

- **RQ1, feasibility.** What share of real Maven projects build in a Nix sandbox from a
  Maven-Lockfile lockfile alone, with one pinned fetch per artifact? What are the causes
  of failure, and how frequent is each?
- **RQ2, accuracy.** For the project's dependencies, how do SBOMs derived from the build
  graph compare with those of existing generators, measured against ground truth?
- **RQ3, coverage.** Which components appear in the build-derived SBOM that generators
  omit (plugins and their dependencies, the JDK, native libraries)? Does including them
  change the findings of a vulnerability scanner?
- **RQ4, traceability (optional).** What share of the components can be linked to a
  matching independent rebuild from source, using existing rebuild datasets?

## Approach

1. **Lockfile to Nix.** Generate a lockfile with Maven-Lockfile, outside Nix, in a normal
   Maven run with network access. This step is not sandboxed and is trusted. The lockfile
   is then committed next to the project as an input. A Nix function reads the JSON and
   produces one `fetchurl` per artifact, using the recorded URL and checksum, then
   assembles them into a local Maven repository layout.
2. **Sandboxed build.** Run Maven offline against that repository inside a Nix
   derivation. No network is available, so any undeclared artifact makes the build fail.
3. **SBOM from the graph.** Each artifact is now a node in the Nix build graph. Emit
   CycloneDX with a package URL and verified checksum per component, either by extending
   an existing tool (bombon or sbomnix) or with a small dedicated exporter.
4. **Baseline.** Build the same projects with the stock nixpkgs Maven helper (one bundle)
   and with the existing Java generators, for comparison.

## Evaluation

- **Corpus.** Start with the 26 projects of [1], so results are directly comparable. Then
  extend to a few hundred projects sampled from Maven Central or Reproducible Central,
  with stated selection criteria (builds with a recent Maven, single build system).
- **Ground truth.** For dependencies: the classpath Maven resolves. For build-time
  components: every artifact Maven downloads in an instrumented build that starts from
  an empty local repository.
- **Metrics.** Build success rate (RQ1). Missed components, spurious components and wrong
  version or checksum, per tool (RQ2). Count and kind of additional components, and the
  difference in scanner findings (RQ3). Share of components with a matching rebuild (RQ4).
- **Failure taxonomy.** Classify every failed build and every mismatch. Expected classes:
  missing POM checksums, artifacts downloaded by plugins at run time, classifiers,
  snapshots, private repositories, Maven offline-mode quirks.

## Deliverables

- An open-source tool: Maven-Lockfile to Nix, one fetch per artifact.
- Maven support contributed to an existing Nix SBOM tool, if the maintainers accept it.
- A public dataset of builds, SBOMs and classified failures.
- A thesis, and a paper if the results support one.

## Plan

Assumes about 12 months of research. Adjust to the program.

| Months | Work |
|---|---|
| 1–2 | Learn Nix. Reproduce [1] on a few projects. Pilot on 20 projects. |
| 3–5 | Build the lockfile-to-Nix tool. Run the 26 projects of [1]. |
| 6–8 | Scale to the full corpus. Failure taxonomy. Baselines. |
| 9–10 | RQ3 scanner comparison. RQ4 if time allows. |
| 11–12 | Writing. Upstream contributions. |

**Go/no-go after the pilot (month 2):** if fewer than about a third of the 20 pilot
projects build, narrow the project to the failure study, or reconsider the approach.

## Risks

- **Confirming a known result.** If the only finding is that lockfiles give accurate
  SBOMs for Java, [5] already covers it. RQ1's taxonomy and RQ3 are the protection.
- **Low build success.** A small share of buildable projects would bias RQ2 and RQ3.
  The pilot is there to find out early.
- **Overlap.** Determinate Systems has SBOM tooling for Nix and has said it plans to
  publish more. Kettle (arXiv 2605.08363) is unread and may overlap.
- **Trust in lockfile generation.** The lockfile is produced by an unsandboxed Maven run.
  If that run resolves a malicious artifact, the lockfile pins it and the Nix build
  reproduces it faithfully. The approach guarantees completeness and integrity relative
  to the lockfile, not that the lockfile's contents are benign.
- **Limits of the approach.** It does not detect code bundled inside another jar, does
  not separate run-time from build-time components without extra work, and does not
  improve the matching of components to vulnerability databases.

## To verify before sending this to a supervisor

- Whether Maven-Lockfile records each dependency's own POM with a checksum. Offline Maven
  needs those POMs, and Nix cannot fetch them pinned without a checksum.
- Whether the common Java SBOM generators really omit build plugins.
- The current state of mvn2nix and similar tools.
- The coverage of existing rebuild datasets (Reproducible Central, OSS-Rebuild) for RQ4.
- The content of Kettle, the "Nix State of the SBOM" blog post and the FOSDEM 2026 talk.

## Relation to the 3-credit project

`notes/project-proposal.md` describes a smaller pipeline project (Nix build, SBOM, SLSA
provenance and signing on a self-hosted GitLab). That pipeline can run this project's
experiments, and this proposal is the "rigorous SBOM study" and "Maven support" listed
there as later work.

## References

1. Balliu et al., "Challenges of Producing Software Bill of Materials for Java", 2023. arXiv:2303.11102
2. Gamage, Gonzalez Fernandez, Baudry, "Software Bills of Materials in Maven Central", 2025. arXiv:2501.13832
3. Gamage, Tiwari, Monperrus, Baudry, "The Design Space of Lockfiles Across Package Managers", Empirical Software Engineering, 2026. arXiv:2505.04834
4. Schmid, Lundell, Monperrus, Gamage, Baudry (author order to confirm), Maven-Lockfile, 2025. arXiv:2510.00730
5. "A Reality Check on SBOM-based Vulnerability Management: An Empirical Study and A Path Forward", 2025. arXiv:2511.20313
6. Sharma, Baudry, Monperrus, "Causes and Canonicalization of Unreproducible Builds in Java", IEEE TSE, 2025. arXiv:2504.21679
7. Malka, Zacchiroli, Zimmermann, "Does Functional Package Management Enable Reproducible Builds at Scale? Yes.", 2025. arXiv:2501.15919
8. "Nix State of the SBOM", NixOS Discourse, December 2025. https://discourse.nixos.org/t/nix-state-of-the-sbom/73629
9. "Describing Nix closures using SBOMs", FOSDEM 2026. https://fosdem.org/2026/schedule/event/8SNMXT-describing_nix_closures_using_sboms
