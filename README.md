# Majority Verified: Single-Gate Threshold Circuit

Formally verified threshold gate that computes majority on 8-bit inputs.

## Overview

**Majority**: MAJ(x) = 1 iff more than half the bits are set.

For 8 bits: MAJ(x) = 1 iff HW(x) ≥ 5.

## Network Architecture

Single threshold gate:
- Weights: `[1, 1, 1, 1, 1, 1, 1, 1]`
- Bias: `-5`
- Output: `1` if `HW >= 5`, else `0`

**Total: 1 neuron, 9 parameters**

## Coq Proofs

```coq
Theorem network_correct_exhaustive : verify_all = true.
Theorem network_correct_constructive : forall x0 x1 x2 x3 x4 x5 x6 x7,
  predict [x0; x1; x2; x3; x4; x5; x6; x7] = majority [x0; x1; x2; x3; x4; x5; x6; x7].
Theorem gate_iff_majority : forall x0 x1 x2 x3 x4 x5 x6 x7,
  gate ones8 (-5) [...] = Nat.leb 5 (hamming_weight [...]).
```

All proofs axiom-free.

## Distribution

For 8-bit inputs (256 total):
- Majority (HW ≥ 5): 93 inputs
- Minority (HW ≤ 4): 163 inputs

## Parametric Construction

For n-bit inputs, majority uses:
- Weights: n ones
- Bias: `-(n/2 + 1)`

Fires iff `HW > n/2`.

## Related Work

| Repo | Function | Neurons | Params |
|------|----------|---------|--------|
| [threshold-logic-verified](https://github.com/CharlesCNorton/threshold-logic-verified) | Parity | 14 | 139 |
| [modm-verified](https://github.com/CharlesCNorton/modm-verified) | MOD-m | varies | varies |
| **majority-verified** | Majority | 1 | 9 |

## License

MIT
