import OMAStatements.S_mo_470654

open Matrix
open OMA.S_mo_470654

namespace ThetaResolvent

private theorem pencil_unit {J : Type} [Fintype J] [DecidableEq J]
    {D : Matrix J J ℂ} (hD : D.IsHermitian) {z : ℂ} (hz : z.im ≠ 0) :
    IsUnit (pencil z D) := by
  have hscalar : algebraMap ℂ (Matrix J J ℂ) z = Matrix.scalar J z := by
    rw [Algebra.algebraMap_eq_smul_one]
    ext a b
    by_cases h : a = b <;> simp [Matrix.scalar_apply, h]
  by_contra hnot
  have hmem : z ∈ spectrum ℂ D := by
    change ¬ IsUnit (algebraMap ℂ (Matrix J J ℂ) z - D)
    simpa only [hscalar, pencil] using hnot
  rw [hD.spectrum_eq_image_range] at hmem
  obtain ⟨r,_,heq⟩ := hmem
  have heq' : (r : ℂ) = z := heq
  exact hz (by simpa only [Complex.ofReal_im] using congrArg Complex.im heq'.symm)

private theorem pencil_blocks {I J : Type} [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]
    (H : Matrix I I ℂ) (E : Matrix I J ℂ) (D : Matrix J J ℂ) (z : ℂ) :
    pencil z (Matrix.fromBlocks H E E.conjTranspose D) =
      Matrix.fromBlocks (pencil z H) (-E) (-E.conjTranspose) (pencil z D) := by
  ext u v
  cases u <;> cases v <;> simp [pencil, Matrix.scalar_apply, Matrix.diagonal_apply]

end ThetaResolvent

theorem OMA.solution : type_of% @OMA.S_mo_470654.main := by
  intro I _ _ D H E hD hH z hz
  dsimp only
  let a := pencil z H
  let b := -E
  let c := -E.conjTranspose
  let k := pencil z D
  have hk : IsUnit k := ThetaResolvent.pencil_unit hD hz
  have hP : IsUnit (Matrix.fromBlocks a b c k) := by
    have hh := ThetaResolvent.pencil_unit (hH.fromBlocks rfl hD : 
      (Matrix.fromBlocks H E E.conjTranspose D).IsHermitian) hz
    rw [ThetaResolvent.pencil_blocks] at hh
    exact hh
  let _ : Invertible k := Classical.choice ((nonempty_invertible_iff_isUnit k).mpr hk)
  let _ : Invertible (Matrix.fromBlocks a b c k) :=
    Classical.choice ((nonempty_invertible_iff_isUnit _).mpr hP)
  have hS : IsUnit (a - b * ⅟k * c) :=
    Matrix.isUnit_fromBlocks_iff_of_invertible₂₂.mp hP
  let _ : Invertible (a - b * ⅟k * c) :=
    Classical.choice ((nonempty_invertible_iff_isUnit _).mpr hS)
  refine ⟨hk, ?_, ?_, ?_⟩
  · simpa only [Matrix.invOf_eq_nonsing_inv] using hS
  · simpa only [Matrix.invOf_eq_nonsing_inv] using Matrix.det_fromBlocks₂₂ a b c k
  · simpa only [Matrix.invOf_eq_nonsing_inv] using Matrix.invOf_fromBlocks₂₂_eq a b c k

