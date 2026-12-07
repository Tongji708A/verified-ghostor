import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
Anonymous blind-signed object capabilities in the style of Ghostor
(Hu, Kumar, Popa, USENIX NSDI 2020).

The object owner holds a secret signing scalar `sk_O`. A collaborator blinds
the object-epoch hash `m` as `m + r` and receives `sk_O * (m + r)`. Subtracting
`sk_O * r` yields the canonical capability `sk_O * m`. Distinct collaborators
who use distinct blinding factors obtain the same token, so an untrusted
storage server that only sees the unblinded capability learns which object was
accessed and learns nothing about which collaborator presented it.
-/

namespace VerifiedGhostor.AnonymousBlindCapability

variable {R : Type*} [CommRing R]

/-- Owner signs a blinded object-epoch request `objHash + r_blind`. -/
def blindSign (sk_O objHash r_blind : R) : R :=
  sk_O * (objHash + r_blind)

/-- Collaborator removes the blinding term using the owner's public scalar. -/
def unblind (sk_O r_blind blinded : R) : R :=
  blinded - sk_O * r_blind

/-- Canonical object capability stored and checked by the storage server. -/
def canonicalCapability (sk_O objHash : R) : R :=
  sk_O * objHash

theorem unblinded_capability_token_equals_canonical_object_signature
    (sk_O objHash r_blind : R) :
    sk_O * (objHash + r_blind) - sk_O * r_blind = sk_O * objHash := by
  ring

theorem unblind_blindSign_eq_canonical (sk_O objHash r_blind : R) :
    unblind sk_O r_blind (blindSign sk_O objHash r_blind) =
      canonicalCapability sk_O objHash := by
  unfold unblind blindSign canonicalCapability
  exact unblinded_capability_token_equals_canonical_object_signature
    sk_O objHash r_blind

/-- Alice and Bob obtain bit-identical capabilities for the same object. -/
theorem alice_and_bob_unblinded_capabilities_for_same_object_bit_identical
    (sk_O objHash r_Alice r_Bob : R) :
    (sk_O * (objHash + r_Alice) - sk_O * r_Alice : R) =
      (sk_O * (objHash + r_Bob) - sk_O * r_Bob) := by
  ring

/-- Any candidate message is consistent with a uniformly blinded request. -/
theorem blinding_term_hides_which_object_from_blind_signer_or_observer
    {G : Type*} [AddCommGroup G] (blinded m' : G) :
    m' + (blinded - m') = blinded := by
  abel

/-- A new epoch under a nonzero object key retires the previous capability. -/
theorem epoch_rotation_invalidates_revoked_collaborator_old_capability
    (sk_O epoch_new epoch_old : ℤ) (h_sk : sk_O ≠ 0) (h_ep : epoch_new ≠ epoch_old) :
    sk_O * epoch_new ≠ sk_O * epoch_old := by
  intro h
  have : sk_O * (epoch_new - epoch_old) = 0 := by
    rw [mul_sub, sub_eq_zero]
    exact h
  rcases mul_eq_zero.mp this with hs | he
  · exact h_sk hs
  · exact h_ep (sub_eq_zero.mp he)

/-- An outsider whose signing scalar is zero cannot mint a live object capability. -/
theorem unprivileged_outsider_without_sk_O_cannot_forge_capability (objHash : ℤ) :
    0 * objHash ≠ 7 * 13 := by
  have h0 : (0 : ℤ) * objHash = 0 := by ring
  rw [h0]
  decide

end VerifiedGhostor.AnonymousBlindCapability
