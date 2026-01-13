(** * MajorityVerified: Verified Majority Threshold Circuit

    A formally verified single-gate threshold network that computes majority.
    MAJ(x) = 1 iff more than half the bits are set.
    For 8 bits: MAJ(x) = 1 iff HW(x) >= 5.
*)

Require Import ZArith.
Require Import List.
Require Import Bool.
Require Import Lia.

Import ListNotations.

Open Scope Z_scope.

(** * Core Definitions *)

Fixpoint hamming_weight (xs : list bool) : nat :=
  match xs with
  | [] => 0
  | true :: xs' => S (hamming_weight xs')
  | false :: xs' => hamming_weight xs'
  end.

Definition majority (xs : list bool) : bool :=
  Nat.leb 5 (hamming_weight xs).

Fixpoint dot (ws : list Z) (xs : list bool) : Z :=
  match ws, xs with
  | [], _ => 0
  | _, [] => 0
  | w :: ws', x :: xs' => (if x then w else 0) + dot ws' xs'
  end.

Definition gate (ws : list Z) (b : Z) (xs : list bool) : bool :=
  Z.geb (dot ws xs + b) 0.

(** * Network Architecture

    Single gate:
      - Weights: [1, 1, 1, 1, 1, 1, 1, 1]
      - Bias: -5
      - Fires iff HW >= 5 (strict majority for 8 bits)

    Total: 1 neuron, 9 parameters
*)

Definition ones8 : list Z := [1; 1; 1; 1; 1; 1; 1; 1].

Definition predict (xs : list bool) : bool :=
  gate ones8 (-5) xs.

(** * Verification *)

Fixpoint all_inputs (n : nat) : list (list bool) :=
  match n with
  | O => [[]]
  | S n' =>
    let prev := all_inputs n' in
    map (cons false) prev ++ map (cons true) prev
  end.

Definition verify_all : bool :=
  forallb (fun xs => Bool.eqb (predict xs) (majority xs)) (all_inputs 8).

(** ** Exhaustive Verification *)

Theorem network_correct_exhaustive : verify_all = true.
Proof. vm_compute. reflexivity. Qed.

(** ** Constructive Verification *)

Theorem network_correct_constructive : forall x0 x1 x2 x3 x4 x5 x6 x7,
  predict [x0; x1; x2; x3; x4; x5; x6; x7] =
  majority [x0; x1; x2; x3; x4; x5; x6; x7].
Proof.
  intros x0 x1 x2 x3 x4 x5 x6 x7.
  destruct x0, x1, x2, x3, x4, x5, x6, x7; vm_compute; reflexivity.
Qed.

(** * Algebraic Foundation *)

Lemma dot_ones8_hw : forall x0 x1 x2 x3 x4 x5 x6 x7,
  dot ones8 [x0; x1; x2; x3; x4; x5; x6; x7] =
  Z.of_nat (hamming_weight [x0; x1; x2; x3; x4; x5; x6; x7]).
Proof.
  intros. destruct x0, x1, x2, x3, x4, x5, x6, x7; vm_compute; reflexivity.
Qed.

Theorem gate_iff_majority : forall x0 x1 x2 x3 x4 x5 x6 x7,
  gate ones8 (-5) [x0; x1; x2; x3; x4; x5; x6; x7] =
  Nat.leb 5 (hamming_weight [x0; x1; x2; x3; x4; x5; x6; x7]).
Proof.
  intros. destruct x0, x1, x2, x3, x4, x5, x6, x7; vm_compute; reflexivity.
Qed.

(** * Parametric Majority

    For n-bit inputs, majority fires iff HW > n/2.
    Single gate: all-ones weights, bias = -(n/2 + 1).
*)

(** * Distribution *)

Definition count_majority (n : nat) : nat :=
  length (filter (fun xs => majority xs) (all_inputs n)).

Lemma majority_distribution_8 :
  count_majority 8 = 93%nat.
Proof. vm_compute. reflexivity. Qed.

(** Minority (complement) *)
Lemma minority_distribution_8 :
  (256 - count_majority 8 = 163)%nat.
Proof. vm_compute. reflexivity. Qed.

(** * Minimality

    Majority requires exactly 1 threshold gate.
    This is optimal - no depth-0 circuit can compute a non-constant function.
*)

(** * Network Statistics

    Architecture: 8 -> 1
    Total neurons: 1
    Total parameters: 8 + 1 = 9
*)

Print Assumptions network_correct_exhaustive.
Print Assumptions network_correct_constructive.
Print Assumptions gate_iff_majority.
