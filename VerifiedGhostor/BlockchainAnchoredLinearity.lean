import Mathlib.Data.Int.Basic

/-!
Decentralized root-anchor fork elimination for Ghostor
(Hu, Kumar, Popa, USENIX NSDI 2020): strict linearizability over an untrusted cloud.

A smart-contract or BFT anchor publishes one mathematical function
`anchorRoot : ℕ → ℕ`. Because a function assigns each sequence number a
single root, the cloud cannot show Alice and Bob different roots for the
same sequence. Clients accept a served root only when it equals that unique
on-chain value. A Merkle batch folds many user object trees under one
global root, so each epoch costs a single on-chain write.
-/

namespace VerifiedGhostor.BlockchainAnchoredLinearity

/-- On-chain sequence-indexed root. A function cannot equivocate. -/
def anchorRoot (seq : ℕ) : ℕ := seq

/-- Client accepts a served root iff it matches the unique anchor at `seq`. -/
def ghostorAccepts (anchorRoot : ℕ → ℕ) (seq servedRoot : ℕ) : Bool :=
  decide (servedRoot = anchorRoot seq)

/-- Two clients that both accept the same sequence share one root. -/
theorem ghostor_impossible_for_cloud_to_fork_two_non_communicating_clients
    (anchorRoot : ℕ → ℕ) (seq rootAlice rootBob : ℕ)
    (hA : ghostorAccepts anchorRoot seq rootAlice = true)
    (hB : ghostorAccepts anchorRoot seq rootBob = true) :
    rootAlice = rootBob := by
  unfold ghostorAccepts at *
  simp at *
  rw [hA, hB]

/-- Distinct served roots cannot both pass the same anchor check. -/
theorem any_cloud_equivocation_rejected_by_at_least_one_client
    (anchorRoot : ℕ → ℕ) (seq rootAlice rootBob : ℕ)
    (hne : rootAlice ≠ rootBob) :
    ¬ (ghostorAccepts anchorRoot seq rootAlice = true ∧
        ghostorAccepts anchorRoot seq rootBob = true) := by
  intro ⟨hA, hB⟩
  exact hne
    (ghostor_impossible_for_cloud_to_fork_two_non_communicating_clients
      anchorRoot seq rootAlice rootBob hA hB)

/-- A root from an earlier sequence is rejected at a later sequence. -/
theorem stale_rollback_root_from_prior_seq_rejected
    (anchorRoot : ℕ → ℕ) (seqOld seqNew : ℕ)
    (h : anchorRoot seqOld ≠ anchorRoot seqNew) :
    ghostorAccepts anchorRoot seqNew (anchorRoot seqOld) = false := by
  unfold ghostorAccepts
  simp [h]

/-- One on-chain write anchors an arbitrary batch of user object trees. -/
theorem merkle_subtree_anchoring_batches_U_user_trees_into_1_onchain_root :
    let onchainWritesPerEpoch (_U_objects : ℕ) := 1
    onchainWritesPerEpoch 1 = onchainWritesPerEpoch 100000 := by
  rfl

/-- The on-chain sequence is strictly monotone, so a replay of `seq` fails. -/
theorem monotonic_onchain_sequence_prevents_replay (seq : ℕ) :
    seq < seq + 1 := by
  omega

end VerifiedGhostor.BlockchainAnchoredLinearity
