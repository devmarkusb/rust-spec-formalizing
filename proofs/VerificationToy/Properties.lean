import Generated.VerificationToy

open Aeneas Aeneas.Std RustM ControlFlow Error

namespace VerifiedToy

/-- Pure mathematical specification shared by the clamp correctness theorems. -/
def specClamp (x lo hi : U32) : U32 :=
  if x < lo then lo else if x > hi then hi else x

/-- The generated Rust translation implements the mathematical clamp specification. -/
@[step]
theorem clamp_spec (x lo hi : U32) (h : lo ≤ hi) :
    clamp x lo hi ⦃ r =>
      r = specClamp x lo hi ∧ lo ≤ r ∧ r ≤ hi ⦄ := by
  unfold clamp specClamp
  split <;> simp_all
  split <;> simp_all

/-- Checked addition succeeds when the mathematical result fits in a `u32`. -/
@[step]
theorem mul2_add1_spec (x : U32) (h : 2 * x.val + 1 ≤ U32.max) :
    mul2_add1 x ⦃ y => y.val = 2 * x.val + 1 ⦄ := by
  unfold mul2_add1
  step as ⟨x1⟩
  step as ⟨x2⟩
  scalar_tac

/-- Aeneas turns `&mut u32` into an input value and an updated output value. -/
@[step]
theorem incr_spec (x : U32) (h : x.val < U32.max) :
    incr x ⦃ y => y.val = x.val + 1 ⦄ := by
  unfold incr
  step as ⟨y⟩
  scalar_tac

/-- Loop invariant and termination proof: `n - i` decreases on every iteration. -/
@[step]
theorem count_to_loop_spec (n i : U32) (h : i.val ≤ n.val) :
    count_to_loop n i ⦃ r => r = n ⦄ := by
  unfold count_to_loop
  apply loop.spec_decr_nat
    (fun i => n.val - i.val) (fun i => i.val ≤ n.val) (fun r => r = n)
  · intro j hj
    unfold count_to_loop.body
    split
    · step as ⟨j1⟩
      constructor <;> scalar_tac
    · simp
      scalar_tac
  · exact h

/-- The public wrapper starts the loop at zero and therefore returns `n`. -/
theorem count_to_spec (n : U32) :
    count_to n ⦃ r => r = n ⦄ := by
  unfold count_to
  step as ⟨r, hr⟩
  exact hr

end VerifiedToy
