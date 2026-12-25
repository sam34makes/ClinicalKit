# ClinicalKit

Tested, cited medical calculators for Swift. Zero dependencies.

Health-app developers keep rewriting the same formulas (BMI, eGFR, QTc, Glasgow
Coma Scale, pneumonia and sepsis scores), often from a blog post, with no tests
and no reference. ClinicalKit gives you each formula once, with:

- **A citation** to the original publication or guideline, available in code;
  every DOI is checked against the Crossref registry
- **Reference-value tests** worked out by hand from the published equations
- **Input validation** that rejects common unit mix-ups, such as height in
  centimeters, or creatinine in µmol/L passed as mg/dL and the reverse
- **No dependencies**: Foundation only, on iOS, macOS, watchOS, tvOS, visionOS and Linux

> [!IMPORTANT]
> **For education and prototyping only. Not a medical device.**
> ClinicalKit has not been clinically validated or reviewed by a regulator. Do
> not use it to diagnose, treat or make decisions about real patients. If your
> app gives medical advice, you are responsible for regulatory approval (for
> example FDA or CE marking) and clinical validation.

## Calculators

### Kidney, body and labs

| Calculator | Type | Output | Source |
| --- | --- | --- | --- |
| Body mass index | `BodyMassIndex` | kg/m², WHO adult category | WHO TRS 894 (2000) |
| eGFR (CKD-EPI 2021, race-free) | `EstimatedGFR` | mL/min/1.73 m², KDIGO G1–G5 | [Inker et al., NEJM 2021](https://doi.org/10.1056/NEJMoa2102953) |
| Creatinine clearance (Cockcroft-Gault) | `CreatinineClearance` | mL/min, for drug dosing | [Cockcroft & Gault, Nephron 1976](https://doi.org/10.1159/000180580) |
| Anion gap, albumin-corrected | `AnionGap` | mmol/L | [Figge et al., Crit Care Med 1998](https://doi.org/10.1097/00003246-199811000-00019) |

### Heart and circulation

| Calculator | Type | Output | Source |
| --- | --- | --- | --- |
| QTc: Bazett, Fridericia, Framingham | `CorrectedQT` | ms | [Bazett 1920](https://doi.org/10.1111/j.1542-474X.1997.tb00325.x); [Fridericia 1920](https://doi.org/10.1046/j.1542-474X.2003.08413.x); [Sagie et al. 1992](https://doi.org/10.1016/0002-9149(92)90562-D) |
| CHA₂DS₂-VASc and CHA₂DS₂-VA | `StrokeRiskScore` | 0–9 and 0–8 | [Lip et al., Chest 2010](https://doi.org/10.1378/chest.09-1584); [ESC AF Guidelines 2024](https://doi.org/10.1093/eurheartj/ehae176) |
| Wells score for pulmonary embolism | `WellsPulmonaryEmbolism` | 0–12.5, two- and three-tier | [Wells et al., Thromb Haemost 2000](https://doi.org/10.1055/s-0037-1613830) |
| Mean arterial pressure | `MeanArterialPressure` | mmHg | Klabunde, *Cardiovascular Physiology Concepts*, 3rd ed. (2021) |

### Acute care

| Calculator | Type | Output | Source |
| --- | --- | --- | --- |
| Glasgow Coma Scale | `GlasgowComaScale` | 3–15, E/V/M notation, severity | [Teasdale & Jennett, Lancet 1974](https://doi.org/10.1016/S0140-6736(74)91639-0) |
| CURB-65 (pneumonia severity) | `CURB65` | 0–5, risk group | [Lim et al., Thorax 2003](https://doi.org/10.1136/thorax.58.5.377) |
| qSOFA (Sepsis-3) | `QuickSOFA` | 0–3, positive at ≥ 2 | [Seymour et al., JAMA 2016](https://doi.org/10.1001/jama.2016.0288) |

## Installation

Swift Package Manager: in Xcode, choose **File → Add Package Dependencies…** and
enter:

```text
https://github.com/sam34makes/ClinicalKit
```

Or add it to `Package.swift`:

```swift
.package(url: "https://github.com/sam34makes/ClinicalKit", from: "0.2.0")
```

## Usage

```swift
import ClinicalKit

let bmi = try BodyMassIndex(weightKilograms: 70, heightMeters: 1.75)
bmi.value      // 22.857…
bmi.category   // .normal

let egfr = try EstimatedGFR(creatinineMgPerDeciliter: 1.0, ageYears: 60, sex: .male)
egfr.reportedValue  // 86
egfr.stage          // .g2

// Lab results in SI units work too
let egfrSI = try EstimatedGFR(creatinineMicromolesPerLiter: 88.4, ageYears: 60, sex: .male)

let gcs = GlasgowComaScale(eye: .toSound, verbal: .confused, motor: .obeysCommands)
gcs.notation   // "E3 V4 M6"
gcs.total      // 13
gcs.severity   // .mild

let risk = try StrokeRiskScore(ageYears: 72, sex: .female, hypertension: true, diabetes: true)
risk.chadsVASc  // 4
risk.chadsVA    // 3 (2024 ESC score, no sex point)

let qtc = try CorrectedQT(qtMilliseconds: 400, heartRate: 100)
qtc.bazett      // 516.4 ms (over-corrects at high heart rates)
qtc.fridericia  // 474.3 ms

let curb = try CURB65(confusion: false, ureaMillimolesPerLiter: 8.2,
                      respiratoryRate: 31, systolic: 118, diastolic: 72, ageYears: 71)
curb.score      // 3
curb.riskGroup  // .high

let gap = try AnionGap(sodium: 135, chloride: 98, bicarbonate: 22)
gap.value                                              // 15
try gap.albuminCorrected(albuminGramsPerDeciliter: 3)  // 17.5

// Every calculator exposes its source
EstimatedGFR.citation.url  // "https://doi.org/10.1056/NEJMoa2102953"
```

Input outside the supported range throws instead of returning a wrong number:

```swift
do {
    _ = try BodyMassIndex(weightKilograms: 70, heightMeters: 175)  // centimeters by mistake
} catch {
    print(error)  // heightMeters = 175.0 is outside the supported range 1.0...2.5.
}
```

Some mistakes cannot be detected, so check these yourself:

- **Units that overlap.** 154 lb passed as 154 kg is a possible weight, and a BUN
  of 15 mg/dL passed as urea in mmol/L is a possible urea.
- **Risk factors you leave out.** In `StrokeRiskScore` and
  `WellsPulmonaryEmbolism` they count as absent, so missing data lowers the score.
- **Glasgow Coma Scale components that cannot be tested**, for example speech in
  an intubated patient. `.none` means tested and absent. The
  [official GCS site](https://www.glasgowcomascale.org/faq/) says not to use 1
  for an untestable component and not to report a total.

## Design choices

- **Values are unrounded.** Round for display yourself. `EstimatedGFR` adds
  `reportedValue` because laboratories report eGFR as a whole number, and KDIGO
  staging uses that reported number.
- **`Sex` only selects published coefficients.** It does not try to describe
  gender identity; it exists because some equations were derived with
  sex-specific constants.
- **Supported ranges are deliberately conservative.** They are there to catch
  unit errors, not to judge whether a value is clinically plausible.
- **Both CHA₂DS₂-VASc and CHA₂DS₂-VA** are provided, because the 2024 ESC
  guidelines moved to the version without the sex point, and many apps and
  textbooks still use the older score.

## Alternatives

Checked in December 2026. A GitHub search did not find another Swift library of
this kind. In other languages:

| Project | Language | Compared with ClinicalKit |
| --- | --- | --- |
| [clincalc](https://github.com/ohtf/clincalc) | Rust, with a CLI and Python package | Many more calculators (QRISK3, NEWS2, SOFA…), with references; AGPL-3.0 |
| [medcalc](https://github.com/paulish/medcalc) | TypeScript | Has SOFA, GRACE, HAS-BLED and NEWS2, which ClinicalKit does not; MIT |
| [kidney.epi](https://cran.r-project.org/package=kidney.epi) | R | Kidney only, with many more eGFR equations; LGPL |

Choose ClinicalKit if you want a small, MIT-licensed set of calculators that runs
natively in a Swift app.

## Contributing

Corrections and new calculators are welcome, as long as they come with a
citation and reference-value tests. See [CONTRIBUTING.md](CONTRIBUTING.md).
If you find a wrong result, please
[open an issue](https://github.com/sam34makes/ClinicalKit/issues) with the
inputs, the expected value and its source.

## License

[MIT](LICENSE). Maintained by [sam34makes](https://github.com/sam34makes), a
medical student and Apple Developer Academy student.
