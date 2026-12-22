# Discussion notes: supply-chain security with Nix (2026-11-20)

## Potential supervisors (Montreal)
- **Benoit Baudry (Université de Montréal, DIRO)**: best fit. Ex-KTH CHAINS project
  (software supply chain); Maven-Lockfile (2025), reproducible builds, SBOMs. Mitacs project
  "Hardening the software build supply chain". Confirm current affiliation.
- **Diego Elias Costa (Concordia)**: dependency management, npm/Maven/Go ecosystems.
- **Maxime Lamothe (Polytechnique)**: build systems.
- Also: Mohammad Hamdaqa, Foutse Khomh (Polytechnique); unverified: Emad Shihab (Concordia),
  Ali Ouni (ÉTS), Mohammad Mannan (Concordia CIISE).
- ÉTS is relevant for project-based (applied) programs. External Nix/Guix contacts:
  Ludovic Courtès (Guix, Inria), Stefano Zacchiroli (Reproducible Builds, Télécom Paris).

## Key concepts
- **SBOM** = *what is in* the artifact. **SLSA provenance** = *how it was built*. Both are
  in-toto attestations bound to the **same artifact digest**; an SBOM is only as
  trustworthy as the build that produced it.
- **CycloneDX/SPDX are formats, not tools.** Generators (Syft, Trivy, cdxgen, sbomnix,
  bombon, genealogos) can emit the same format; comparisons are about content.
- **Source vs container scanning**: source = declared dependencies (lock files); binary/container
  = what actually shipped. CISA SBOM types: Source, Build, Analyzed, Deployed, Runtime.
- **Nix**: the derivation graph is a *complete declaration*, enforced by the sandbox. System
  libraries and the toolchain are nodes in the graph, so Nix tools see them; lock-file tools don't.
  - Available after **evaluation** (no build needed); the runtime closure needs a build.
  - Overapproximates (declared ≠ used); nixpkgs patches are declared and traceable.
  - **Fixed-output derivations (FODs)** are the true external inputs (URL + hash).
  - Language deps: `cargoHash`, `npmDepsHash`, `vendorHash`, Maven `mvnHash` are **one opaque
    FOD**; `cargoLock.lockFile` / `importNpmLock` give one node per package.
- Nix does not need NixOS: it runs on any Linux (including CI runners). Substituting from
  cache.nixos.org means trusting Hydra; record substituters/keys in provenance.

## Existing tools (checked)
- **bombon**: vendored-dependency SBOMs via `passthruVendoredSbom` for **Rust, npm, pnpm, Go**
  (`nix/passthru-vendored.nix`). **No Maven support**, no related issues/PRs. A Maven version
  would need `cyclonedx-maven-plugin` available offline (separate FOD for the plugin repo
  recommended; parsing `.m2` directly overapproximates).
- **sbomnix**: SBOMs plus a `provenance` tool producing SLSA v1.0 JSON for flakes/derivations.
  No signing, CI integration, isolation model or verification; `resolvedDependencies` is all
  build-time derivations (or direct only).
- **genealogos** (Tweag), **FlakeBOM** (Determinate Systems, paying customers only).
- Read: NixOS Discourse "Nix State of the SBOM"; Malka/Zacchiroli/Zimmermann 2025 (Nix
  reproducibility at scale); Baudry et al. Maven-Lockfile (arXiv 2510.00730);
  Kettle (arXiv 2605.08363, unread).

## SLSA on self-hosted GitLab
- Public Sigstore keyless signing won't trust a private GitLab OIDC issuer, so use **cosign
  with keys** (protected variable → Vault later) or run your own Sigstore.
- L3 needs build/sign separation: protected signing runner holding the key, re-evaluating the flake.
- **Never put `gitlab-runner` in Nix `trusted-users`** (store/cache poisoning).
- GitLab's built-in artifact provenance is a useful generic baseline to compare against.

## Strongest trust model (later)
- Full source build + minimal bootstrap seed. Guix has a full-source bootstrap; Nix's
  `minimal-bootstrap` is in progress. Expensive (hours; GitHub's 6 h job limit).
- Remaining trust: language registries ship binaries (Maven jars, wheels, minified npm);
  release tarballs ≠ git (xz backdoor); build host; the source itself.
- Idea: record **per-component origin** in SBOM/provenance and enforce policies on it.

## Roadmap
1. 3-credit DESS project (see `project-proposal.md`).
2. Later: bombon Maven support; FOD-based provenance + origin tracking upstreamed to sbomnix;
   full L3 isolation with attack-based evaluation; reproducible-rebuild attestations;
   rigorous SBOM accuracy study.
