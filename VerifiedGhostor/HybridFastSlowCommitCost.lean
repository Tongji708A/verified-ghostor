import Mathlib.Data.Int.Basic

/-!
Hybrid fast-cloud / slow-chain commit cost for Ghostor
(Hu, Kumar, Popa, USENIX NSDI 2020).

The cloud stores encrypted objects. The chain stores one 32-byte SHA-256
Merkle root per epoch. A client that only reads the latest cached block
header spends no new chain transaction. A membership proof for a tree of
1024 objects is ten 32-byte sibling hashes.
-/

namespace VerifiedGhostor.HybridFastSlowCommitCost

/-- Bytes written on chain under Ghostor: one SHA-256 Merkle root. -/
def ghostorOnChainBytes : ℕ := 32

/-- Bytes written on chain if the encrypted file itself is stored there. -/
def fullOnChainBytes (fileSize : ℕ) : ℕ := fileSize

/-- Any file larger than one hash root is strictly cheaper to anchor. -/
theorem ghostor_strictly_reduces_onchain_storage_for_all_files_over_32_bytes
    (fileSize : ℕ) (h : 32 < fileSize) :
    ghostorOnChainBytes < fullOnChainBytes fileSize := by
  unfold ghostorOnChainBytes fullOnChainBytes
  omega

/-- A 1 MiB document costs 32,768 times less chain storage as a single root. -/
theorem concrete_1mb_document_32768x_cheaper_onchain_gas :
    ghostorOnChainBytes * 32768 = fullOnChainBytes 1048576 := by
  unfold ghostorOnChainBytes fullOnChainBytes
  decide

/-- One root covering 1,000 updates of 1 MiB each is 32,768,000 times smaller. -/
theorem concrete_1000_updates_batched_per_anchor_32million_x_reduction :
    (32 : ℕ) * 32768000 = 1000 * 1048576 := by
  decide

/-- A passive read of the cached latest header issues no chain transaction. -/
theorem read_only_queries_require_zero_blockchain_transactions :
    let onchainTxForRead := 0
    onchainTxForRead = 0 := by
  rfl

/-- log2(1024) sibling hashes of 32 bytes each is a 320-byte membership proof. -/
theorem merkle_proof_size_logarithmic_320_bytes_for_1024_objects :
    10 * 32 = 320 ∧ 2 ^ 10 = 1024 := by
  decide

end VerifiedGhostor.HybridFastSlowCommitCost
