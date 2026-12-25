import XCTest
@testable import ClinicalKit

// Reference values below were worked out by hand from the published equations
// (shown in comments) and cross-checked with an independent implementation.
// When changing a formula, update these only with a cited source.

final class BodyMassIndexTests: XCTestCase {
    func testValue() throws {
        // 70 / 1.75² = 22.857…
        let bmi = try BodyMassIndex(weightKilograms: 70, heightMeters: 1.75)
        XCTAssertEqual(bmi.value, 22.857, accuracy: 0.001)
        XCTAssertEqual(bmi.category, .normal)
    }

    func testWHOCategoryBoundaries() throws {
        // Height 1 m makes BMI equal to the weight, so boundaries are exact.
        let cases: [(Double, BodyMassIndex.Category)] = [
            (18.4, .underweight), (18.5, .normal), (24.9, .normal),
            (25.0, .overweight), (29.9, .overweight), (30.0, .obesityClassI),
            (34.9, .obesityClassI), (35.0, .obesityClassII), (39.9, .obesityClassII),
            (40.0, .obesityClassIII),
        ]
        for (weight, expected) in cases {
            // Use weight 20+ by scaling height: BMI = w / h². Keep h = 1.0.
            if weight < BodyMassIndex.weightRange.lowerBound { continue }
            let bmi = try BodyMassIndex(weightKilograms: weight, heightMeters: 1.0)
            XCTAssertEqual(bmi.category, expected, "BMI \(weight)")
        }
        // 18.4 needs a taller person: 46 kg at 1.58 m ≈ 18.43
        XCTAssertEqual(try BodyMassIndex(weightKilograms: 46, heightMeters: 1.58).category, .underweight)
    }

    func testExactBoundaryIsNotLostToFloatingPoint() throws {
        // 64 / 1.60² is exactly 25, but in Double arithmetic it is 24.999999999999996.
        let cases: [(weight: Double, height: Double, category: BodyMassIndex.Category)] = [
            (64, 1.6, .overweight),        // 25
            (76.8, 1.6, .obesityClassI),   // 30
            (89.6, 1.6, .obesityClassII),  // 35
            (129.6, 1.8, .obesityClassIII), // 40
            (63.9, 1.6, .normal),          // 24.96, really below the cut-off
        ]
        for c in cases {
            let bmi = try BodyMassIndex(weightKilograms: c.weight, heightMeters: c.height)
            XCTAssertEqual(bmi.category, c.category, "\(c)")
        }
    }

    func testRejectsCentimetersAndNonFinite() {
        XCTAssertThrowsError(try BodyMassIndex(weightKilograms: 70, heightMeters: 175)) { error in
            XCTAssertEqual(
                error as? ClinicalKitError,
                .outOfRange(parameter: "heightMeters", value: 175, validRange: 1.0...2.5)
            )
        }
        XCTAssertThrowsError(try BodyMassIndex(weightKilograms: .nan, heightMeters: 1.7))
        XCTAssertThrowsError(try BodyMassIndex(weightKilograms: 70, heightMeters: .infinity))
    }
}

final class EstimatedGFRTests: XCTestCase {
    func testReferenceValues() throws {
        // Male 60 y, Scr 1.0: 142 × (1.0/0.9)^−1.2 × 0.9938^60 = 86.16
        // Female 50 y, Scr 0.7: 142 × 1 × 0.9938^50 × 1.012 = 105.30
        // Female 70 y, Scr 1.5: 142 × (1.5/0.7)^−1.2 × 0.9938^70 × 1.012 = 37.26
        // Female 30 y, Scr 0.5: 142 × (0.5/0.7)^−0.241 × 0.9938^30 × 1.012 = 129.32
        // Male 80 y, Scr 3.0: 142 × (3.0/0.9)^−1.2 × 0.9938^80 = 20.36
        // Male 40 y, Scr 0.9: 142 × 1 × 0.9938^40 = 110.73
        let cases: [(scr: Double, age: Double, sex: Sex, expected: Double, stage: EstimatedGFR.Stage)] = [
            (1.0, 60, .male, 86.16, .g2),
            (0.7, 50, .female, 105.30, .g1),
            (1.5, 70, .female, 37.26, .g3b),
            (0.5, 30, .female, 129.32, .g1),
            (3.0, 80, .male, 20.36, .g4),
            (0.9, 40, .male, 110.73, .g1),
        ]
        for c in cases {
            let egfr = try EstimatedGFR(creatinineMgPerDeciliter: c.scr, ageYears: c.age, sex: c.sex)
            XCTAssertEqual(egfr.value, c.expected, accuracy: 0.01, "\(c)")
            XCTAssertEqual(egfr.stage, c.stage, "\(c)")
        }
    }

    func testMicromolarInputMatchesMilligrams() throws {
        let mg = try EstimatedGFR(creatinineMgPerDeciliter: 1.0, ageYears: 60, sex: .male)
        let umol = try EstimatedGFR(creatinineMicromolesPerLiter: 88.4, ageYears: 60, sex: .male)
        XCTAssertEqual(mg.value, umol.value, accuracy: 1e-9)
    }

    func testStagingUsesReportedValue() throws {
        // 59.6 is reported as 60, which is G2 rather than G3a.
        XCTAssertEqual(EstimatedGFR.Stage.g2, stage(forReported: 60))
        XCTAssertEqual(EstimatedGFR.Stage.g3a, stage(forReported: 59))
        XCTAssertEqual(EstimatedGFR.Stage.g5, stage(forReported: 14))
        XCTAssertEqual(EstimatedGFR.Stage.g4, stage(forReported: 15))
    }

    func testRejectsChildrenAndImplausibleCreatinine() {
        XCTAssertThrowsError(try EstimatedGFR(creatinineMgPerDeciliter: 0.5, ageYears: 12, sex: .male))
        XCTAssertThrowsError(try EstimatedGFR(creatinineMgPerDeciliter: 88, ageYears: 40, sex: .male))
        XCTAssertThrowsError(try EstimatedGFR(creatinineMicromolesPerLiter: .nan, ageYears: 40, sex: .male))
    }

    func testRejectsMilligramsPassedAsMicromoles() {
        // 10 mg/dL is kidney failure (eGFR 5, G5). Read as 10 µmol/L it would be G1.
        for mgPerDeciliter in [0.1, 1.0, 9.0, 10.0, 20.0] {
            XCTAssertThrowsError(
                try EstimatedGFR(creatinineMicromolesPerLiter: mgPerDeciliter, ageYears: 60, sex: .male)
            ) { error in
                XCTAssertEqual(error as? ClinicalKitError, .outOfRange(
                    parameter: "creatinineMicromolesPerLiter", value: mgPerDeciliter, validRange: 21...1768
                ))
            }
        }
    }

    func testMicromolarRangeEndsAreAccepted() throws {
        XCTAssertEqual(try EstimatedGFR(creatinineMicromolesPerLiter: 21, ageYears: 60, sex: .male).stage, .g1)
        XCTAssertEqual(try EstimatedGFR(creatinineMicromolesPerLiter: 1768, ageYears: 60, sex: .male).stage, .g5)
    }

    func testCitationLinksToDOI() {
        XCTAssertEqual(EstimatedGFR.citation.url, "https://doi.org/10.1056/NEJMoa2102953")
    }

    /// Finds an input whose reported value is `target` and returns its stage.
    private func stage(forReported target: Int) -> EstimatedGFR.Stage? {
        var scr = 0.1
        while scr <= 20 {
            if let e = try? EstimatedGFR(creatinineMgPerDeciliter: scr, ageYears: 60, sex: .male),
               e.reportedValue == target {
                return e.stage
            }
            scr += 0.0005
        }
        return nil
    }
}

final class GlasgowComaScaleTests: XCTestCase {
    func testTotalsAndNotation() {
        let gcs = GlasgowComaScale(eye: .toSound, verbal: .confused, motor: .obeysCommands)
        XCTAssertEqual(gcs.total, 13)
        XCTAssertEqual(gcs.notation, "E3 V4 M6")
        XCTAssertEqual(gcs.severity, .mild)
    }

    func testExtremesAndBands() {
        XCTAssertEqual(GlasgowComaScale(eye: .none, verbal: .none, motor: .none).total, 3)
        XCTAssertEqual(GlasgowComaScale(eye: .spontaneous, verbal: .oriented, motor: .obeysCommands).total, 15)
        XCTAssertEqual(GlasgowComaScale(eye: .toPressure, verbal: .sounds, motor: .normalFlexion).severity, .severe) // 8
        XCTAssertEqual(GlasgowComaScale(eye: .toPressure, verbal: .words, motor: .normalFlexion).severity, .moderate) // 9
        XCTAssertEqual(GlasgowComaScale(eye: .toSound, verbal: .confused, motor: .localising).severity, .moderate) // 12
    }

    func testEveryCombinationIsInRange() {
        for e in GlasgowComaScale.Eye.allCases {
            for v in GlasgowComaScale.Verbal.allCases {
                for m in GlasgowComaScale.Motor.allCases {
                    XCTAssertTrue((3...15).contains(GlasgowComaScale(eye: e, verbal: v, motor: m).total))
                }
            }
        }
    }
}

final class StrokeRiskScoreTests: XCTestCase {
    func testNoRiskFactors() throws {
        XCTAssertEqual(try StrokeRiskScore(ageYears: 50, sex: .male).chadsVASc, 0)
        XCTAssertEqual(try StrokeRiskScore(ageYears: 50, sex: .female).chadsVASc, 1)
        XCTAssertEqual(try StrokeRiskScore(ageYears: 50, sex: .female).chadsVA, 0)
    }

    func testAgeBands() throws {
        XCTAssertEqual(try StrokeRiskScore(ageYears: 64, sex: .male).chadsVASc, 0)
        XCTAssertEqual(try StrokeRiskScore(ageYears: 65, sex: .male).chadsVASc, 1)
        XCTAssertEqual(try StrokeRiskScore(ageYears: 74, sex: .male).chadsVASc, 1)
        XCTAssertEqual(try StrokeRiskScore(ageYears: 75, sex: .male).chadsVASc, 2)
    }

    func testMaximumScores() throws {
        let all = try StrokeRiskScore(
            ageYears: 80, sex: .female,
            congestiveHeartFailure: true, hypertension: true, diabetes: true,
            priorStrokeOrTIAOrThromboembolism: true, vascularDisease: true
        )
        XCTAssertEqual(all.chadsVASc, 9)
        XCTAssertEqual(all.chadsVA, 8)
    }

    func testTypicalPatient() throws {
        // 72-year-old woman with hypertension and diabetes: 1 (age) + 1 + 1 + 1 (sex) = 4
        let score = try StrokeRiskScore(ageYears: 72, sex: .female, hypertension: true, diabetes: true)
        XCTAssertEqual(score.chadsVASc, 4)
        XCTAssertEqual(score.chadsVA, 3)
    }

    func testRejectsInvalidAge() {
        XCTAssertThrowsError(try StrokeRiskScore(ageYears: 10, sex: .male))
        XCTAssertThrowsError(try StrokeRiskScore(ageYears: .nan, sex: .male))
    }
}

final class MeanArterialPressureTests: XCTestCase {
    func testValues() throws {
        XCTAssertEqual(try MeanArterialPressure(systolic: 120, diastolic: 80).value, 93.333, accuracy: 0.001)
        XCTAssertEqual(try MeanArterialPressure(systolic: 90, diastolic: 60).value, 70, accuracy: 0.001)
    }

    func testRejectsSwappedValues() {
        XCTAssertThrowsError(try MeanArterialPressure(systolic: 80, diastolic: 120))
    }
}

final class CitationTests: XCTestCase {
    /// The README promises a source for every calculator; keep that true.
    func testEveryCalculatorHasACitation() {
        let citations: [(String, Citation)] = [
            ("BodyMassIndex", BodyMassIndex.citation),
            ("EstimatedGFR", EstimatedGFR.citation),
            ("EstimatedGFR staging", EstimatedGFR.stagingCitation),
            ("GlasgowComaScale", GlasgowComaScale.citation),
            ("StrokeRiskScore", StrokeRiskScore.citation),
            ("StrokeRiskScore VA", StrokeRiskScore.vaCitation),
            ("MeanArterialPressure", MeanArterialPressure.citation),
            ("CorrectedQT Bazett", CorrectedQT.bazettCitation),
            ("CorrectedQT Fridericia", CorrectedQT.fridericiaCitation),
            ("CorrectedQT Framingham", CorrectedQT.framinghamCitation),
            ("CreatinineClearance", CreatinineClearance.citation),
            ("CURB65", CURB65.citation),
            ("WellsPulmonaryEmbolism", WellsPulmonaryEmbolism.citation),
            ("QuickSOFA", QuickSOFA.citation),
            ("AnionGap", AnionGap.correctionCitation),
        ]
        for (name, citation) in citations {
            XCTAssertFalse(citation.text.isEmpty, "\(name) needs a citation")
            if let doi = citation.doi {
                XCTAssertTrue(doi.hasPrefix("10."), "\(name) DOI should start with 10.")
                XCTAssertEqual(citation.url, "https://doi.org/\(doi)")
            } else {
                XCTAssertNil(citation.url)
            }
        }
    }
}
