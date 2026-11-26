//! One executable Rust implementation, checked in two different ways:
//! intrinsic contracts with Verus and extrinsic Lean proofs after Aeneas extraction.

#![cfg_attr(feature = "verus", feature(proc_macro_hygiene))]

#[cfg(feature = "verus")]
use vstd::prelude::*;

#[cfg(feature = "verus")]
verus! {

/// Mathematical specification of `clamp`, independent of its executable body.
pub open spec fn spec_clamp(x: u32, lo: u32, hi: u32) -> u32 {
    if x < lo {
        lo
    } else if x > hi {
        hi
    } else {
        x
    }
}

} // verus!

/// Restrict `x` to the inclusive range `[lo, hi]`.
#[cfg_attr(feature = "verus", verus_spec(result =>
    requires
        lo <= hi,
    ensures
        lo <= result,
        result <= hi,
        result == spec_clamp(x, lo, hi),
))]
pub fn clamp(x: u32, lo: u32, hi: u32) -> u32 {
    if x < lo {
        lo
    } else if x > hi {
        hi
    } else {
        x
    }
}

/// Compute `2 * x + 1` with checked Rust arithmetic.
#[cfg_attr(feature = "verus", verus_spec(result =>
    requires
        2 * (x as int) + 1 <= u32::MAX as int,
    ensures
        result as int == 2 * (x as int) + 1,
))]
pub fn mul2_add1(x: u32) -> u32 {
    (x + x) + 1
}

/// Increment a mutable reference, demonstrating Verus's old/final state and
/// Aeneas's functional translation of mutable borrows.
#[cfg_attr(feature = "verus", verus_spec(
    requires
        *old(x) < u32::MAX,
    ensures
        *final(x) == *old(x) + 1,
))]
pub fn incr(x: &mut u32) {
    *x += 1;
}

/// Count from zero to `n`, demonstrating a loop invariant and termination.
#[cfg_attr(feature = "verus", verus_spec(result =>
    ensures
        result == n,
))]
pub fn count_to(n: u32) -> u32 {
    let mut i = 0;
    #[cfg_attr(feature = "verus", verus_spec(
        invariant
            i <= n,
        decreases
            n - i,
    ))]
    while i < n {
        i += 1;
    }
    i
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn clamp_handles_all_regions() {
        assert_eq!(clamp(4, 10, 20), 10);
        assert_eq!(clamp(15, 10, 20), 15);
        assert_eq!(clamp(25, 10, 20), 20);
    }

    #[test]
    fn arithmetic_and_mutation_work() {
        assert_eq!(mul2_add1(20), 41);
        let mut x = 41;
        incr(&mut x);
        assert_eq!(x, 42);
    }

    #[test]
    fn loop_reaches_the_bound() {
        assert_eq!(count_to(0), 0);
        assert_eq!(count_to(100), 100);
    }
}
