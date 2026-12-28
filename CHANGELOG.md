# Changelog

## Unreleased

Safety fixes. No formula or medical cut-off changed, and no API was removed, but
some inputs that used to return a number now throw:

- Creatinine in mg/dL passed to the µmol/L initializers of `EstimatedGFR` and
  `CreatinineClearance` is now rejected. Before, 10 mg/dL (kidney failure) read
  as 10 µmol/L gave an eGFR of 183 (G1) and a clearance of 688 mL/min. The
  accepted range is now 21–1768 µmol/L (`EstimatedGFR.creatinineMicromolesRange`),
  and the error names the µmol/L parameter.
- `BodyMassIndex.category` no longer drops a category at an exact cut-off
  because of floating-point error: 64 kg at 1.60 m (BMI 25) was `.normal` and is
  now `.overweight`. `value` is unchanged.
- `CURB65` and `QuickSOFA` reject a respiratory rate of 0, which is usually a
  missing value and hid a point.
- `CURB65` rejects a diastolic pressure higher than the systolic pressure, as
  `MeanArterialPressure` already did.
- Document mistakes that cannot be detected, including Glasgow Coma Scale
  components that are not testable.

## 0.2.0 — 2026-11-28

Six new calculators, each with a verified citation, input validation and
reference-value tests (36 tests in total):

- `CorrectedQT`: QTc by Bazett, Fridericia and Framingham
- `CreatinineClearance`: Cockcroft-Gault, with creatinine in mg/dL or µmol/L
- `CURB65`: community-acquired pneumonia severity and risk group
- `WellsPulmonaryEmbolism`: two-tier and three-tier interpretations
- `QuickSOFA`: Sepsis-3 bedside score
- `AnionGap`: with albumin correction

Also:

- Add `MeanArterialPressure.citation`. The 0.1.0 README and release notes said
  every calculator had a citation, but this one did not.
- Add a test that every calculator has a citation and a well-formed DOI link.
- Every DOI in the package was checked against the Crossref registry.
- Add `CITATION.cff` so the package can be cited.

## 0.1.0 — 2026-11-28

Initial release: body mass index (WHO), eGFR (CKD-EPI 2021, race-free, with
KDIGO staging), Glasgow Coma Scale, CHA₂DS₂-VASc and CHA₂DS₂-VA, and mean
arterial pressure. Every calculator has a citation, input validation and
reference-value tests.
