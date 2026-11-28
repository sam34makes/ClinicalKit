# ClinicalKit

Tested, cited medical calculators for Swift. Zero dependencies.

Health-app developers keep rewriting the same formulas (BMI, eGFR, Glasgow Coma
Scale, stroke-risk scores), often from a blog post, with no tests and no
reference. ClinicalKit gives you each formula once, with:

- **A citation** to the original publication or guideline, available in code
- **Reference-value tests** worked out by hand from the published equations
- **Input validation** that rejects unit mix-ups, such as height in centimeters
  or creatinine in µmol/L passed as mg/dL
- **No dependencies**: Foundation only, on iOS, macOS, watchOS, tvOS, visionOS and Linux

> [!IMPORTANT]
> **For education and prototyping only. Not a medical device.**
> ClinicalKit has not been clinically validated or reviewed by a regulator. Do
> not use it to diagnose, treat or make decisions about real patients. If your
> app gives medical advice, you are responsible for regulatory approval (for
> example FDA or CE marking) and clinical validation.

## Calculators

| Calculator | Type | Output | Source |
| --- | --- | --- | --- |
| Body mass index | `BodyMassIndex` | kg/m², WHO adult category | WHO TRS 894 (2000) |
| eGFR (CKD-EPI 2021, race-free) | `EstimatedGFR` | mL/min/1.73 m², KDIGO G1–G5 | [Inker et al., NEJM 2021](https://doi.org/10.1056/NEJMoa2102953) |
| Glasgow Coma Scale | `GlasgowComaScale` | 3–15, E/V/M notation, severity | [Teasdale & Jennett, Lancet 1974](https://doi.org/10.1016/S0140-6736(74)91639-0) |
| CHA₂DS₂-VASc and CHA₂DS₂-VA | `StrokeRiskScore` | 0–9 and 0–8 | [Lip et al., Chest 2010](https://doi.org/10.1378/chest.09-1584); [ESC AF Guidelines 2024](https://doi.org/10.1093/eurheartj/ehae176) |
| Mean arterial pressure | `MeanArterialPressure` | mmHg | Klabunde, *Cardiovascular Physiology Concepts*, 3rd ed. (2021) |

## Installation

Swift Package Manager: in Xcode, choose **File → Add Package Dependencies…** and
enter:

```text
https://github.com/sam34makes/ClinicalKit
```

Or add it to `Package.swift`:

```swift
.package(url: "https://github.com/sam34makes/ClinicalKit", from: "0.1.0")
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

// Every calculator exposes its source
EstimatedGFR.citation.url  // "https://doi.org/10.1056/NEJMoa2102953"
```

Invalid input throws instead of returning a wrong number:

```swift
do {
    _ = try BodyMassIndex(weightKilograms: 70, heightMeters: 175)  // centimeters by mistake
} catch {
    print(error)  // heightMeters = 175.0 is outside the supported range 1.0...2.5.
}
```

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

## Contributing

Corrections and new calculators are welcome, as long as they come with a
citation and reference-value tests. See [CONTRIBUTING.md](CONTRIBUTING.md).
If you find a wrong result, please
[open an issue](https://github.com/sam34makes/ClinicalKit/issues) with the
inputs, the expected value and its source.

## License

[MIT](LICENSE). Maintained by [sam34makes](https://github.com/sam34makes), a
medical student and Apple Developer Academy student.
