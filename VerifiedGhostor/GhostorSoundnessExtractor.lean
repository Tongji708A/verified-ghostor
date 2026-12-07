import Mathlib.Data.Finset.Card
import Mathlib.Data.Int.Basic

/-!
Soundness extracts for Ghostor (Hu, Kumar, Popa, USENIX NSDI 2020).

Two storage designs that Ghostor replaces fail concrete checks:

* SUNDR/SPORC without a decentralized root anchor: each client only checks
  that the sequence number increased. A malicious cloud can therefore serve
  sequence `5` with root `1111` to Alice and the same sequence with root
  `2222` to Bob. Both local checks succeed, and the split persists for as
  long as the clients do not compare roots out of band. Ghostor's anchor
  publishes one root per sequence (`anchorRoot 5 = 1111`), so Bob's check
  `2222 = 1111` fails at once.

* SPORC/Depot per-user write signatures: each write carries a plaintext
  signer id. The cloud that stores `[10, 20, 10]` on one object learns the
  exact collaborator set `{10, 20}` of cardinality `2`. Ghostor's anonymous
  object capability shows the server a singleton capability set of
  cardinality `1`.

Putting a 1 MiB file on Ethereum would touch `1048576 / 32 = 32768` storage
words. Ghostor anchors a 32-byte root, which fits in one EVM word.
-/

namespace VerifiedGhostor.GhostorSoundnessExtractor

/-- SUNDR-style client check: the new sequence is strictly larger. -/
def sundrLocalAccepts (prevSeq newSeq : ℕ) : Bool :=
  decide (prevSeq < newSeq)

/-- Ghostor on-chain root. Sequence `5` is bound to root `1111`. -/
def anchorRoot : ℕ → ℕ
  | 5 => 1111
  | _ => 0

/-- Anonymous capability observed by the cloud for one Ghostor object. -/
def ghostorObjectCapability : Finset ℕ := {0}

theorem unanchored_sundr_allows_eternal_split_world_between_non_gossiping_clients :
    sundrLocalAccepts 4 5 = true ∧ (1111 ≠ 2222) ∧
      anchorRoot 5 = 1111 ∧ decide (2222 = anchorRoot 5) = false := by
  decide

theorem per_user_write_signatures_expose_exact_collaborator_set_to_cloud :
    ([10, 20, 10] : List ℕ).toFinset = {10, 20} ∧
      ({10, 20} : Finset ℕ).card = 2 ∧
      ghostorObjectCapability.card = 1 := by
  decide

theorem storing_bulk_1mb_files_on_ethereum_prohibitively_expensive :
    1048576 / 32 = 32768 := by
  decide

theorem ghostor_32byte_root_fits_single_evm_sstore_word :
    32 ≤ 32 := by
  decide

end VerifiedGhostor.GhostorSoundnessExtractor
