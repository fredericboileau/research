# Reading checklist

Read top to bottom. Paths are relative to this folder. See `README.md` for what each
paper is about.

## Stage 1: vocabulary (read these first)

- [ ] 1. Ladisa 2022, taxonomy of supply chain attacks. Read the taxonomy figure, skim the rest.
      [`1-supply-chain-attacks/ladisa2022-taxonomy-of-supply-chain-attacks_2204.04008v2.pdf`](1-supply-chain-attacks/ladisa2022-taxonomy-of-supply-chain-attacks_2204.04008v2.pdf)
- [ ] 2. SLSA website: "About SLSA", "Threats and mitigations", "Build track levels".
      https://slsa.dev
- [ ] 3. Torres-Arias 2019, in-toto.
      [`4-slsa-provenance-signing/torres-arias2019-in-toto-supply-chain-integrity_usenix-sec19.pdf`](4-slsa-provenance-signing/torres-arias2019-in-toto-supply-chain-integrity_usenix-sec19.pdf)
- [ ] 4. Balliu 2023, challenges of producing SBOMs for Java.
      [`2-sbom/balliu2023-challenges-producing-sbom-java_2303.11102v2.pdf`](2-sbom/balliu2023-challenges-producing-sbom-java_2303.11102v2.pdf)
- [ ] 5. Lamb 2021, reproducible builds.
      [`5-reproducible-builds/lamb2021-reproducible-builds-supply-chain-integrity_2104.06020v1.pdf`](5-reproducible-builds/lamb2021-reproducible-builds-supply-chain-integrity_2104.06020v1.pdf)
- [ ] 6. Dolstra 2004, the original Nix paper.
      [`6-nix/dolstra2004-nix-safe-policy-free-deployment_lisa04.pdf`](6-nix/dolstra2004-nix-safe-policy-free-deployment_lisa04.pdf)

## Stage 2: what the Nix + Maven proposal builds on

- [ ] 7. Schmid 2025, Maven-Lockfile. Read before the pilot.
      [`3-lockfiles-dependencies/schmid2025-maven-lockfile_2510.00730v2.pdf`](3-lockfiles-dependencies/schmid2025-maven-lockfile_2510.00730v2.pdf)
- [ ] 8. Gamage 2025, design space of lockfiles.
      [`3-lockfiles-dependencies/gamage2025-design-space-of-lockfiles_2505.04834v3.pdf`](3-lockfiles-dependencies/gamage2025-design-space-of-lockfiles_2505.04834v3.pdf)
- [ ] 9. Zhou 2025, reality check on SBOM-based vulnerability management.
      [`2-sbom/zhou2025-reality-check-sbom-vulnerability-management_2511.20313v2.pdf`](2-sbom/zhou2025-reality-check-sbom-vulnerability-management_2511.20313v2.pdf)
- [ ] 10. Asad 2026, Kettle. Check for overlap with the proposal.
      [`4-slsa-provenance-signing/asad2026-kettle-attested-builds-provenance_2605.08363v1.pdf`](4-slsa-provenance-signing/asad2026-kettle-attested-builds-provenance_2605.08363v1.pdf)
- [ ] 11. "Nix State of the SBOM" blog post and thread.
      https://discourse.nixos.org/t/nix-state-of-the-sbom/73629
- [ ] 12. Sharma 2025, unreproducible builds in Java.
      [`5-reproducible-builds/sharma2025-unreproducible-builds-java_2504.21679v4.pdf`](5-reproducible-builds/sharma2025-unreproducible-builds-java_2504.21679v4.pdf)
- [ ] 13. Malka 2025, Nix reproducible builds at scale.
      [`5-reproducible-builds/malka2025-nix-reproducible-builds-at-scale_2501.15919v2.pdf`](5-reproducible-builds/malka2025-nix-reproducible-builds-at-scale_2501.15919v2.pdf)

## Stage 3: SLSA, provenance and signing in practice

- [ ] 14. Tamanna 2024, challenges in deploying SLSA.
      [`4-slsa-provenance-signing/tamanna2024-challenges-deploying-slsa_2409.05014v2.pdf`](4-slsa-provenance-signing/tamanna2024-challenges-deploying-slsa_2409.05014v2.pdf)
- [ ] 15. Kalu 2024, industry interviews on software signing.
      [`4-slsa-provenance-signing/kalu2024-industry-interviews-software-signing_2406.08198v3.pdf`](4-slsa-provenance-signing/kalu2024-industry-interviews-software-signing_2406.08198v3.pdf)
- [ ] 16. Kalu 2025, usability of Sigstore.
      [`4-slsa-provenance-signing/kalu2025-why-johnny-adopts-sigstore-usability_2503.00271v6.pdf`](4-slsa-provenance-signing/kalu2025-why-johnny-adopts-sigstore-usability_2503.00271v6.pdf)
- [ ] 17. Okafor 2024, secure design properties for supply chains.
      [`1-supply-chain-attacks/okafor2024-sok-supply-chain-secure-design-properties_2406.10109v1.pdf`](1-supply-chain-attacks/okafor2024-sok-supply-chain-secure-design-properties_2406.10109v1.pdf)

## Stage 4: wider SBOM context

- [ ] 18. Xia 2023, empirical study on SBOMs.
      [`2-sbom/xia2023-sbom-empirical-study-where-we-stand_2301.05362v3.pdf`](2-sbom/xia2023-sbom-empirical-study-where-we-stand_2301.05362v3.pdf)
- [ ] 19. Stalnaker 2023, stakeholder study of SBOMs.
      [`2-sbom/stalnaker2023-boms-away-stakeholder-study_2309.12206v2.pdf`](2-sbom/stalnaker2023-boms-away-stakeholder-study_2309.12206v2.pdf)
- [ ] 20. Gamage 2025, SBOMs in Maven Central.
      [`2-sbom/gamage2025-sboms-in-maven-central_2501.13832v1.pdf`](2-sbom/gamage2025-sboms-in-maven-central_2501.13832v1.pdf)
- [ ] 21. Sharma 2024, SBOM.exe.
      [`2-sbom/sharma2024-sbom-exe-runtime-code-injection-java_2407.00246v1.pdf`](2-sbom/sharma2024-sbom-exe-runtime-code-injection-java_2407.00246v1.pdf)

## Stage 5: optional background

- [ ] 22. Ohm 2020, review of real malicious packages.
      [`1-supply-chain-attacks/ohm2020-backstabbers-knife-collection-attack-review_2005.09535v1.pdf`](1-supply-chain-attacks/ohm2020-backstabbers-knife-collection-attack-review_2005.09535v1.pdf)
- [ ] 23. Soto-Valero 2020, bloated dependencies in Maven.
      [`3-lockfiles-dependencies/soto-valero2020-bloated-dependencies-maven_2001.07808v1.pdf`](3-lockfiles-dependencies/soto-valero2020-bloated-dependencies-maven_2001.07808v1.pdf)
- [ ] 24. Sigstore paper, 2022 ("Sigstore: Software Signing for Everybody"). Not downloaded;
      get it through the university library.

## Stage 6: C/C++ header-trace idea (added 2026-11-21)

- [ ] 25. Bielk 2025, build-observer slides. The closest existing tool.
      [`7-cpp-build-tracing/bielk2025-build-observer-high-quality-sboms-cpp_kth-chains-slides.pdf`](7-cpp-build-tracing/bielk2025-build-observer-high-quality-sboms-cpp_kth-chains-slides.pdf)
- [ ] 26. waybill PR #1452 and issue #1423 (web).
      https://github.com/kusari-oss/waybill/pull/1452
- [ ] 27. Srinivasan 2025, Bomfather.
      [`7-cpp-build-tracing/srinivasan2025-bomfather-ebpf-build-tracing-sbom_2503.02097v1.pdf`](7-cpp-build-tracing/srinivasan2025-bomfather-ebpf-build-tracing-sbom_2503.02097v1.pdf)
- [ ] 28. Tang 2022, CCScanner.
      [`7-cpp-build-tracing/tang2022-ccscanner-cpp-third-party-dependencies_2209.02575v2.pdf`](7-cpp-build-tracing/tang2022-ccscanner-cpp-third-party-dependencies_2209.02575v2.pdf)
- [ ] 29. Seshadri 2024, OmniBOR.
      [`7-cpp-build-tracing/seshadri2024-omnibor-artifact-dependency-graphs_2402.08980v1.pdf`](7-cpp-build-tracing/seshadri2024-omnibor-artifact-dependency-graphs_2402.08980v1.pdf)
- [ ] 30. Yu 2024, correctness of metadata-based SBOM generation.
      [`7-cpp-build-tracing/yu2024-correctness-metadata-based-sbom-generation_dsn24.pdf`](7-cpp-build-tracing/yu2024-correctness-metadata-based-sbom-generation_dsn24.pdf)
- [ ] 31. Bhuiyan 2026, completeness and consistency of GitHub SBOMs.
      [`7-cpp-build-tracing/bhuiyan2026-completeness-consistency-github-sboms_2607.04614v1.pdf`](7-cpp-build-tracing/bhuiyan2026-completeness-consistency-github-sboms_2607.04614v1.pdf)
- [ ] 32. Mirakhorli 2024, landscape study of SBOM tools.
      [`7-cpp-build-tracing/mirakhorli2024-landscape-study-sbom-tools_2402.11151v1.pdf`](7-cpp-build-tracing/mirakhorli2024-landscape-study-sbom-tools_2402.11151v1.pdf)
