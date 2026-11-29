import OMAStatements.S_mo_409070

/-! A strict order of ten minors of a real 2×5 matrix that cannot occur.
The rank order forces three pairwise opposite signs via Plücker identities. -/

namespace MinorOrderWitness

open OMA.S_mo_409070

private def key (i j : Fin 5) : ℕ :=
  match i.val, j.val with
  | 2, 3 => 0
  | 0, 1 => 1
  | 0, 3 => 2
  | 0, 4 => 3
  | 1, 2 => 4
  | 1, 3 => 5
  | 1, 4 => 6
  | 3, 4 => 7
  | 2, 4 => 8
  | 0, 2 => 9
  | _, _ => 10

private theorem key_uniq :
    ∀ i j a b : Fin 5, i < j → a < b → key i j = key a b → i = a ∧ j = b := by
  decide

private def rank (m : MinorIndex 2 5 2) : ℕ := key (m.2.val 0) (m.2.val 1)

private theorem rank_inj : Function.Injective rank := by
  intro x y heq
  have h01 : (0 : Fin 2) < 1 := by decide
  have hx : (x.1.val 0).val < (x.1.val 1).val := x.1.property h01
  have hy : (y.1.val 0).val < (y.1.val 1).val := y.1.property h01
  have ⟨h₀, h₁⟩ := key_uniq _ _ _ _ (x.2.property h01) (y.2.property h01) heq
  apply Prod.ext
  · apply Subtype.ext
    funext t
    fin_cases t
    · apply Fin.ext
      change (x.1.val 0).val = (y.1.val 0).val
      omega
    · apply Fin.ext
      change (x.1.val 1).val = (y.1.val 1).val
      omega
  · apply Subtype.ext
    funext t
    fin_cases t
    · exact h₀
    · exact h₁

private def mi (i j : Fin 5) (h : i < j) : MinorIndex 2 5 2 :=
  (⟨id, strictMono_id⟩, ⟨![i, j], by
    intro a b hab
    fin_cases a <;> fin_cases b
    · norm_num at hab
    · exact h
    · norm_num at hab
    · norm_num at hab⟩)

private def d (X : Matrix (Fin 2) (Fin 5) ℝ) (i j : Fin 5) : ℝ :=
  X 0 i * X 1 j - X 0 j * X 1 i

private theorem cmp (X : Matrix (Fin 2) (Fin 5) ℝ)
    (hx : ∀ a b, rank a < rank b ↔ minorAbs X a < minorAbs X b)
    (i j a b : Fin 5) (hij : i < j) (hab : a < b) (h : key i j < key a b) :
    |d X i j| < |d X a b| := by
  have h' : rank (mi i j hij) < rank (mi a b hab) := h
  simpa [minorAbs, mi, d, Matrix.det_fin_two] using (hx _ _).mp h'

private theorem d_swap (X : Matrix (Fin 2) (Fin 5) ℝ) (i j : Fin 5) :
    d X i j = -d X j i := by
  unfold d
  ring

private theorem abs_mul_lt {a b c e : ℝ} (h₁ : |a| < |c|) (h₂ : |b| < |e|) :
    |a * b| < |c * e| := by
  rw [abs_mul, abs_mul]
  calc
    |a| * |b| ≤ |a| * |e| := mul_le_mul_of_nonneg_left h₂.le (abs_nonneg _)
    _ < |c| * |e| := mul_lt_mul_of_pos_right h₁ (lt_of_le_of_lt (abs_nonneg _) h₂)

private theorem product_neg (a b : ℝ) (ha : |a| < |a - b|) (hb : |b| < |a - b|) :
    a * b < 0 := by
  by_contra! hp
  rcases (mul_nonneg_iff.mp hp) with ⟨ha₀, hb₀⟩ | ⟨ha₀, hb₀⟩
  · rcases le_total b a with h | h
    · rw [abs_of_nonneg ha₀, abs_of_nonneg (sub_nonneg.mpr h)] at ha
      linarith
    · rw [abs_of_nonneg hb₀, abs_of_nonpos (sub_nonpos.mpr h)] at hb
      linarith
  · rcases le_total b a with h | h
    · rw [abs_of_nonpos hb₀, abs_of_nonneg (sub_nonneg.mpr h)] at hb
      linarith
    · rw [abs_of_nonpos ha₀, abs_of_nonpos (sub_nonpos.mpr h)] at ha
      linarith

private theorem wedge_neg (X : Matrix (Fin 2) (Fin 5) ℝ) (i j : Fin 5)
    (ha : |d X 0 i * d X 2 j| < |d X 0 2 * d X i j|)
    (hb : |d X 0 j * d X 2 i| < |d X 0 2 * d X i j|) :
    (d X 0 i * d X 2 i) * (d X 0 j * d X 2 j) < 0 := by
  have h : d X 0 2 * d X i j = d X 0 i * d X 2 j - d X 0 j * d X 2 i := by
    unfold d
    ring
  rw [h] at ha hb
  have hn := product_neg _ _ ha hb
  convert hn using 1; ring

private theorem obstruction (X : Matrix (Fin 2) (Fin 5) ℝ)
    (hx : ∀ a b, rank a < rank b ↔ minorAbs X a < minorAbs X b) : False := by
  have h01 := cmp X hx 0 1 1 3 (by decide) (by decide) (by decide)
  have h03 := cmp X hx 0 3 1 3 (by decide) (by decide) (by decide)
  have h04 := cmp X hx 0 4 1 3 (by decide) (by decide) (by decide)
  have h12 := cmp X hx 1 2 0 2 (by decide) (by decide) (by decide)
  have h23 := cmp X hx 2 3 0 2 (by decide) (by decide) (by decide)
  have h24 := cmp X hx 2 4 0 2 (by decide) (by decide) (by decide)
  have h14 := cmp X hx 1 3 1 4 (by decide) (by decide) (by decide)
  have h34 := cmp X hx 1 4 3 4 (by decide) (by decide) (by decide)
  have h21 : |d X 2 1| < |d X 0 2| := by
    simpa only [d_swap X 2 1, abs_neg] using h12
  have n13 := wedge_neg X 1 3
    (by simpa only [mul_comm (d X 1 3) (d X 0 2)] using abs_mul_lt h01 h23)
    (by simpa only [mul_comm (d X 1 3) (d X 0 2)] using abs_mul_lt h03 h21)
  have n14 := wedge_neg X 1 4
    (by simpa only [mul_comm (d X 1 4) (d X 0 2)] using abs_mul_lt (h01.trans h14) h24)
    (by simpa only [mul_comm (d X 1 4) (d X 0 2)] using abs_mul_lt (h04.trans h14) h21)
  have n34 := wedge_neg X 3 4
    (by simpa only [mul_comm (d X 3 4) (d X 0 2)] using abs_mul_lt (h03.trans <| h14.trans h34) h24)
    (by simpa only [mul_comm (d X 3 4) (d X 0 2)] using abs_mul_lt (h04.trans <| h14.trans h34) h23)
  rcases mul_neg_iff.mp n13 with ⟨hx₁, hx₃⟩ | ⟨hx₁, hx₃⟩ <;>
    rcases mul_neg_iff.mp n14 with ⟨hy₁, hy₄⟩ | ⟨hy₁, hy₄⟩ <;>
    rcases mul_neg_iff.mp n34 with ⟨hz₃, hz₄⟩ | ⟨hz₃, hz₄⟩ <;> linarith

theorem disprove : ¬ (type_of% @OMA.S_mo_409070.main) := by
  intro h
  obtain ⟨X, hX⟩ := h 2 5 2 (by decide) (by decide) (by decide) rank rank_inj
  exact obstruction X hX

end MinorOrderWitness

theorem OMA.disproof : ¬ (type_of% @OMA.S_mo_409070.main) :=
  MinorOrderWitness.disprove
