# Changelog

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
