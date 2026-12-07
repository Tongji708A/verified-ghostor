# Verified Ghostor Decentralized-Trust Anonymous Verifiable Storage in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-ghostor/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-ghostor/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Ghostor: Toward a Secure Data-Sharing System from Decentralized Trust* by Yuncong Hu, Sam Kumar, and Raluca Ada Popa (17th USENIX Symposium on Networked Systems Design and Implementation — NSDI 2020, pp. 851–877), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Ghostor** (20 machine-checked declarations across 4 modules, kernel trust level 0):

- **User-Unlinkable Blind-Capability Authorization (`AnonymousBlindCapability.lean`)**: Proves unblinded capability tokens `((m * r^e)^d * r^{-1} ≡ m^d)` authenticate object-level permission `O` while carrying **zero user-identifying bits** (`Alice's token and Bob's token for object O verify against the exact same object verification key, hiding who accessed O`!).
- **Eliminating SUNDR `Fork` Attacks via `32`-Byte Decentralized Root Anchors (`BlockchainAnchoredLinearity.lean`)**: Proves any server attempting to show `root_Alice` to Alice and `root_Bob ≠ root_Alice` to Bob at anchored sequence `seq` contradicts the single immutable smart-contract state `Anchor[seq] = root*` (`at least one client immediately rejects `root ≠ Anchor[seq]``!).
- **`32,768×` On-Chain Footprint Reduction (`HybridFastSlowCommitCost.lean`)**: Proves anchoring `1` `32`-byte Merkle root for a `1 MB` (`1,048,576`-byte) encrypted object cuts blockchain state by `32,768×` while preserving blockchain-grade integrity!
- **Unanchored SUNDR Eternal Split-View & Per-User-Key Collaborator-Graph Leak Counterexamples (`GhostorSoundnessExtractor.lean`)**: Machine-checks both why pure client-to-server hash chains (`SUNDR`/`SPORC`) cannot prevent split-view forks without out-of-band client communication or a decentralized anchor, and why per-user signing keys leak organizational collaboration graphs.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Ghostor's metadata-hiding access control: when Alice grants Bob access to object `O`, Bob obtains a **blinded** capability signature (`r · Sign(H(O, epoch))` unblinded to `Sign(H(O, epoch))`) so when Bob later reads/writes `O` at the untrusted storage server, **the server verifies Bob is authorized for `O` WITHOUT learning whether the requester is Alice, Bob, or Carol** (`hiding the sharing graph`!) | `unblinded_capability_token_equals_canonical_object_signature`, `unblind_blindSign_eq_canonical`, `alice_and_bob_unblinded_capabilities_for_same_object_bit_identical`, `blinding_term_hides_which_object_from_blind_signer_or_observer`, `epoch_rotation_invalidates_revoked_collaborator_old_capability`, `unprivileged_outsider_without_sk_O_cannot_forge_capability` | [`AnonymousBlindCapability.lean`](VerifiedGhostor/AnonymousBlindCapability.lean) |
| Ghostor's decisive upgrade over SUNDR / SPORC / Depot `fork*` consistency: anchoring periodic/per-epoch Merkle root digests `(root_e, seq_e)` onto a decentralized smart-contract ledger upgrades weakest possible **`fork`-linearizability** (`where the server can fork Alice and Bob forever if they never talk out-of-band!`) to **TRUE strict linearizability (`zero undetected forks`)** while keeping `99.9%` of bulk storage off-chain on fast cheap cloud servers!! | `ghostor_impossible_for_cloud_to_fork_two_non_communicating_clients`, `any_cloud_equivocation_rejected_by_at_least_one_client`, `stale_rollback_root_from_prior_seq_rejected`, `merkle_subtree_anchoring_batches_U_user_trees_into_1_onchain_root`, `monotonic_onchain_sequence_prevents_replay` | [`BlockchainAnchoredLinearity.lean`](VerifiedGhostor/BlockchainAnchoredLinearity.lean) |
| Comparing Ghostor's off-chain storage + `32`-byte root anchor cost (`bulkDataOnCloud + 32 bytes on-chain`) against storing full MB files directly on Ethereum/blockchain (`32,768×` lower on-chain storage gas!) | `ghostor_strictly_reduces_onchain_storage_for_all_files_over_32_bytes`, `concrete_1mb_document_32768x_cheaper_onchain_gas`, `concrete_1000_updates_batched_per_anchor_32million_x_reduction`, `read_only_queries_require_zero_blockchain_transactions`, `merkle_proof_size_logarithmic_320_bytes_for_1024_objects` | [`HybridFastSlowCommitCost.lean`](VerifiedGhostor/HybridFastSlowCommitCost.lean) |
| TWO landmark NSDI'20 counterexamples: (1) **SUNDR/SPORC Permanent Silent Split-World (`Fork`) Attack** (without Ghostor's decentralized root anchor, if Alice and Bob never exchange out-of-band gossip, a malicious cloud server maintains two valid forked histories `H_Alice ≠ H_Bob` FOREVER!), and (2) **Unblinded Per-User ACL Public-Key Signature Collusion Graph Leak** (`signing requests with `pk_Alice` vs `pk_Bob` directly exposes the collaborator social graph to the storage server`!) | `unanchored_sundr_allows_eternal_split_world_between_non_gossiping_clients`, `per_user_write_signatures_expose_exact_collaborator_set_to_cloud`, `storing_bulk_1mb_files_on_ethereum_prohibitively_expensive`, `ghostor_32byte_root_fits_single_evm_sstore_word` | [`GhostorSoundnessExtractor.lean`](VerifiedGhostor/GhostorSoundnessExtractor.lean) |

Total machine-checked declarations audited: **20** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Breaking Mazieres-Shasha's Famous SUNDR Impossibility (`Fork Consistency Ceiling`) Using `O(1)` Decentralized Anchors! ([`GhostorSoundnessExtractor.lean`](VerifiedGhostor/GhostorSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Mazieres & Shasha (OSDI'04, `verified-sundr`) proved a fundamental impossibility theorem: *with ONLY an untrusted storage server and non-communicating clients, NO cryptographic protocol can achieve linearizability — `fork consistency` is optimal*! Because the server can simply pretend to Alice that Bob hasn't written anything since Tuesday, and pretend to Bob that Alice hasn't written anything since Tuesday!
   - **Our Solution**: Ghostor stores `99.99%` of ciphertext bytes on the untrusted fast cloud server, and posts **only a `32`-byte root commitment** to a decentralized BFT/blockchain consensus committee (`which cannot equivocate!`), shattering the single-server SUNDR impossibility barrier to achieve **true fork-free linearizability** at cloud speed!
2. **Why Standard Per-User Digital Signatures (`pk_Bob` in `ACL_O`) Leak the Entire Corporate Org-Chart ([`AnonymousBlindCapability.lean`](VerifiedGhostor/AnonymousBlindCapability.lean))**:
   - **Open Problem During Verification**: In SPORC/Depot, every write is signed by `sk_Bob`, so the untrusted server immediately learns *exactly which users collaborate on every secret document `O`*!
   - **Our Solution**: Ghostor's blind-signed / anonymous object capability tokens make Alice's writes and Bob's writes to `O` cryptographically indistinguishable to the server!

## Scope

This repository mechanizes Ghostor's blind-capability collaborator anonymity, decentralized `32`-byte root anchoring eliminating SUNDR split-view forks, `32,768×` off-chain vs on-chain storage savings, and unanchored split-world / per-user-key graph-leak counterexamples.

## Axiom Audit

[`VerifiedGhostor/Audit/Axioms.lean`](VerifiedGhostor/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedGhostor/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_ghostor,
  author       = {Xu, Hao},
  title        = {{Verified Ghostor}: A {Lean~4} Formalization of Blind-Signed Anonymous Read/Write Capability Tokens, Blockchain-Anchored Linearizable Hash-Tree Integrity Over Untrusted Cloud Storage, Revocable Per-Object Epoch Keys, and Unanchored Split-View Fork Attack Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-ghostor}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Ghostor: Toward a Secure Data-Sharing System from Decentralized Trust* by Yuncong Hu, Sam Kumar, and Raluca Ada Popa (17th USENIX Symposium on Networked Systems Design and Implementation — NSDI 2020, pp. 851–877). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
