# Reading guide

Collected 2026-11-21. File names are `firstauthorYEAR-short-description_ID.pdf`, where the
ID is the arXiv number (or the venue for the two non-arXiv papers).

The one-line descriptions below are from the titles, abstracts and memory. They were not
written from a full read of each paper.

## Start here (in this order)

These six give the vocabulary for everything in the notes and the proposal.

1. **`1-supply-chain-attacks/ladisa2022-taxonomy-of-supply-chain-attacks`**
   What can go wrong, as a tree of attack types. Read the taxonomy figure and skim the rest.
2. **SLSA website** (not a PDF): https://slsa.dev
   Read "About SLSA", "Threats and mitigations" and "Build track levels". Short pages.
   This is what SLSA levels and provenance mean.
3. **`4-slsa-provenance-signing/torres-arias2019-in-toto-supply-chain-integrity`**
   The idea behind attestations: each build step signs a statement of what it did.
   SLSA provenance is one kind of in-toto attestation.
4. **`2-sbom/balliu2023-challenges-producing-sbom-java`**
   What an SBOM is in practice, and why six Java generators disagree. Short magazine
   article, and the direct ancestor of the Nix + Maven proposal.
5. **`5-reproducible-builds/lamb2021-reproducible-builds-supply-chain-integrity`**
   The other way to link a binary to its source: rebuild it and compare.
6. **`6-nix/dolstra2004-nix-safe-policy-free-deployment`**
   The original Nix paper. Explains the store, hashes and why builds are isolated.

## By category

### 1-supply-chain-attacks (background)
- `ohm2020-backstabbers-knife-collection-attack-review`: review of real malicious
  packages on npm, PyPI and RubyGems. Concrete examples.
- `ladisa2022-taxonomy-of-supply-chain-attacks`: the attack taxonomy (start-here #1).
- `okafor2024-sok-supply-chain-secure-design-properties`: frames defences around three
  properties (transparency, validity, separation). Useful for seeing where SBOMs,
  signing and SLSA each fit.

### 2-sbom
- `xia2023-sbom-empirical-study-where-we-stand`: interviews and survey on how SBOMs are
  used and what is missing.
- `stalnaker2023-boms-away-stakeholder-study`: what different stakeholders expect from SBOMs.
- `balliu2023-challenges-producing-sbom-java`: start-here #4.
- `gamage2025-sboms-in-maven-central`: dataset of SBOMs published on Maven Central.
  Relevant to the parked completeness idea.
- `zhou2025-reality-check-sbom-vulnerability-management`: large study finding that
  lockfiles lead to accurate SBOMs. The result the proposal must go beyond.
- `sharma2024-sbom-exe-runtime-code-injection-java`: uses an SBOM at run time to block
  classes that were not in it. Relevant to the lifecycle-comparison idea.

### 3-lockfiles-dependencies
- `gamage2025-design-space-of-lockfiles`: how seven package managers design lockfiles.
- `schmid2025-maven-lockfile`: the tool the proposal builds on. Read before the pilot.
- `soto-valero2020-bloated-dependencies-maven`: declared-but-unused dependencies in
  Maven. Background for the per-jar checks in the completeness notes.

### 4-slsa-provenance-signing
- `torres-arias2019-in-toto-supply-chain-integrity`: start-here #3.
- `tamanna2024-challenges-deploying-slsa`: what goes wrong when projects try to adopt
  SLSA. The closest thing to an empirical SLSA study in this list.
- `kalu2024-industry-interviews-software-signing`: how signing is used in industry.
- `kalu2025-why-johnny-adopts-sigstore-usability`: usability of Sigstore, the signing
  system most SLSA tooling relies on.
- `asad2026-kettle-attested-builds-provenance`: unread, listed in the notes as possible
  overlap with the proposal. Check early.

### 5-reproducible-builds
- `lamb2021-reproducible-builds-supply-chain-integrity`: start-here #5.
- `sharma2025-unreproducible-builds-java`: why Maven Central releases fail to rebuild
  identically. Baudry's group.
- `malka2025-nix-reproducible-builds-at-scale`: how reproducible nixpkgs is, measured
  over years.

### 6-nix
- `dolstra2004-nix-safe-policy-free-deployment`: start-here #6.

## Which readings explain which SLSA question

The five SLSA questions from the discussion, and what to read to follow each.

| Question | Read |
|---|---|
| 1. How accurate is provenance itself? | slsa.dev (provenance format), in-toto, Balliu 2023 (the same study design for SBOMs), Kettle |
| 2. Who verifies provenance, against what? | slsa.dev (verifying artifacts), both Kalu papers, Maven-Lockfile |
| 3. Would SLSA have stopped real attacks? | Ladisa 2022, Ohm 2020, slsa.dev (threats) |
| 4. How much of a dependency tree has provenance? | Tamanna 2024, Gamage 2025 (Maven Central SBOMs, same kind of measurement) |
| 5. Provenance versus reproducible builds | Lamb 2021, Sharma 2025, Malka 2025 |

## Web references (not downloaded)
- SLSA specification: https://slsa.dev
- CycloneDX specification: https://cyclonedx.org/specification/overview/
- Sigstore documentation: https://docs.sigstore.dev
- in-toto: https://in-toto.io
- "Nix State of the SBOM" thread: https://discourse.nixos.org/t/nix-state-of-the-sbom/73629
- nix.dev tutorial: https://nix.dev

## Not found
- The original Sigstore paper ("Sigstore: Software Signing for Everybody", 2022) is not
  on arXiv. Look for it through the university library.

## Added 2026-11-21: 7-cpp-build-tracing

Papers for the C/C++ header-trace idea (see `../notes/cpp-header-trace-sbom-notes.md`).

- `bielk2025-build-observer-high-quality-sboms-cpp_kth-chains-slides`: slides, not a
  paper. The closest existing tool: traces files a build opens and attributes them to
  Debian/RPM packages. Read first.
- `srinivasan2025-bomfather-ebpf-build-tracing-sbom`: eBPF tracing of file accesses
  during a build. Short, evaluated on one build.
- `seshadri2024-omnibor-artifact-dependency-graphs`: records the exact input files of
  each build output.
- `tang2022-ccscanner-cpp-third-party-dependencies`: how C/C++ projects declare
  dependencies, and a scanner that reads build scripts.
- `yu2024-correctness-metadata-based-sbom-generation`: finds errors in SBOM generators
  that rely on metadata. No C/C++.
- `bhuiyan2026-completeness-consistency-github-sboms`: large SBOM accuracy study. Its
  ground-truth checks do not cover C/C++.
- `mirakhorli2024-landscape-study-sbom-tools`: survey of SBOM tools and their reliance
  on package manifests.
