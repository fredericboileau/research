# Project proposal (3 credits, DESS cybersecurity)

## Title
**Signed SBOM and SLSA provenance for Nix builds on a self-hosted GitLab**

## Summary
Build a working end-to-end pipeline using existing tools: a small comparison to justify
tool choices, then build → SBOM → SLSA provenance → signing → verification on a local
GitLab, plus a basic security evaluation. Small but complete, and designed to be extended
later (master's project / thesis).

Budget: ~135 hours (3 credits × 45 h), ~9–10 h/week over one semester.
Confirm the exact expectations with the program/supervisor.

## Scope

### In
1. **Small comparison of Nix SBOM tools**: sbomnix, bombon, genealogos on 5 packages
   (e.g. `jq`, `curl`, one Rust, one Go, one npm). Count components, note what each
   misses, validate against the spec (`cyclonedx-cli validate`). A simple table whose
   purpose is to justify the tool chosen for the pipeline.
2. **GitLab pipeline** on a local runner (shell executor, multi-user Nix daemon):
   - `nix build` of a small flake
   - SBOM with the chosen tool
   - SLSA v1 provenance with sbomnix `provenance`, CI metadata filled in from GitLab variables
   - Signing with cosign, key in a **protected CI variable** (protected branches only)
   - Verification job: `cosign verify-attestation` + simple checks (expected builder, expected flake rev)
3. **Basic threat model + 3 attack tests**:
   - tamper with the artifact after build → verification fails
   - modify the provenance JSON → signature check fails
   - pipeline on an unprotected branch tries to sign → no key access
4. **Report** (~15–20 pages) + demo.

### Out (later expansion)
- Vault / own Sigstore stack, separate protected signing runner (full SLSA Build L3)
- Better `resolvedDependencies` (FODs + flake inputs), per-component origin tracking
  (built locally / substituted / prebuilt registry artifact), upstream contributions to sbomnix
- Full source builds / minimal bootstrap seed
- Rigorous SBOM study with ground truth and normalization
- Maven support for bombon (`passthruVendoredSbom.maven`)

## Hour budget
| Task | Hours |
|---|---|
| Learning: Nix flakes and derivations, SLSA v1, in-toto, cosign | 20 |
| Mini comparison (3 tools × 5 packages) | 20 |
| GitLab + runner + Nix daemon setup | 15 |
| Pipeline: build → SBOM → provenance → sign → verify | 30 |
| Threat model + 3 attack tests | 15 |
| Report + presentation | 25 |
| Buffer | 10 |
| **Total** | **135** |

## Timeline (15 weeks)
- Weeks 1–3: learning + run the SBOM tools by hand
- Weeks 4–5: finish the comparison table
- Weeks 6–7: GitLab and runner setup
- Weeks 8–11: pipeline, end to end
- Weeks 12–13: threat model + attack tests
- Weeks 14–15: report + demo

## Stretch goals (only if ahead of schedule)
- Separate signing job that re-evaluates the flake itself instead of trusting build outputs
- Comparison with GitLab's built-in artifact provenance (`RUNNER_GENERATE_ARTIFACTS_METADATA`)
- One build with `--option substitute false`, recording the time cost

## Before starting
- Confirm with the program/supervisor that this type and size of project fits the 3-credit course.
- Secure a machine for the local GitLab + runner (spare PC, VM, or university server).
