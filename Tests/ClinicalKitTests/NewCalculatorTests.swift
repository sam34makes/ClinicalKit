import XCTest
@testable import ClinicalKit

// Reference values were worked out by hand from the published equations and
// cross-checked with an independent implementation. Comments show the working.

final class CorrectedQTTests: XCTestCase {
    func testAt60BpmAllFormulasEqualQT() throws {
        // RR = 1 s, so every correction leaves QT unchanged.
        let qtc = try CorrectedQT(qtMilliseconds: 400, heartRate: 60)
        XCTAssertEqual(qtc.rrSeconds, 1, accuracy: 1e-12)
        XCTAssertEqual(qtc.bazett, 400, accuracy: 1e-9)
        XCTAssertEqual(qtc.fridericia, 400, accuracy: 1e-9)
        XCTAssertEqual(qtc.framingham, 400, accuracy: 1e-9)
    }

    func testReferenceValues() throws {
        // HR 75 → RR 0.8 s: 400/√0.8 = 447.21; 400/∛0.8 = 430.89; 400 + 154×0.2 = 430.8
        let hr75 = try CorrectedQT(qtMilliseconds: 400, heartRate: 75)
        XCTAssertEqual(hr75.bazett, 447.21, accuracy: 0.01)
        XCTAssertEqual(hr75.fridericia, 430.89, accuracy: 0.01)
        XCTAssertEqual(hr75.framingham, 430.8, accuracy: 0.01)

        // HR 100 → RR 0.6 s: 516.40, 474.25, 461.6
        let hr100 = try CorrectedQT(qtMilliseconds: 400, heartRate: 100)
        XCTAssertEqual(hr100.bazett, 516.40, accuracy: 0.01)
        XCTAssertEqual(hr100.fridericia, 474.25, accuracy: 0.01)
        XCTAssertEqual(hr100.framingham, 461.6, accuracy: 0.01)

        // Bradycardia, HR 50 → RR 1.2 s: 328.63, 338.77, 329.2
        let hr50 = try CorrectedQT(qtMilliseconds: 360, heartRate: 50)
        XCTAssertEqual(hr50.bazett, 328.63, accuracy: 0.01)
        XCTAssertEqual(hr50.fridericia, 338.77, accuracy: 0.01)
        XCTAssertEqual(hr50.framingham, 329.2, accuracy: 0.01)
    }

    func testBazettOvercorrectsAtHighHeartRate() throws {
        let qtc = try CorrectedQT(qtMilliseconds: 450, heartRate: 120)
        XCTAssertGreaterThan(qtc.bazett, qtc.fridericia)
        XCTAssertGreaterThan(qtc.fridericia, qtc.framingham)
    }

    func testRejectsQTInSeconds() {
        XCTAssertThrowsError(try CorrectedQT(qtMilliseconds: 0.4, heartRate: 70))
        XCTAssertThrowsError(try CorrectedQT(qtMilliseconds: 400, heartRate: .nan))
    }
}

final class CreatinineClearanceTests: XCTestCase {
    func testReferenceValues() throws {
        // (140 − 60) × 70 / (72 × 1.0) = 77.78; female × 0.85 = 66.11
        XCTAssertEqual(try CreatinineClearance(ageYears: 60, weightKilograms: 70, creatinineMgPerDeciliter: 1.0, sex: .male).value, 77.78, accuracy: 0.01)
        XCTAssertEqual(try CreatinineClearance(ageYears: 60, weightKilograms: 70, creatinineMgPerDeciliter: 1.0, sex: .female).value, 66.11, accuracy: 0.01)
        // Older, low-weight woman: (140 − 80) × 55 / (72 × 1.4) × 0.85 = 27.83
        XCTAssertEqual(try CreatinineClearance(ageYears: 80, weightKilograms: 55, creatinineMgPerDeciliter: 1.4, sex: .female).value, 27.83, accuracy: 0.01)
    }

    func testMicromolarMatchesMilligrams() throws {
        let mg = try CreatinineClearance(ageYears: 60, weightKilograms: 70, creatinineMgPerDeciliter: 1.0, sex: .male)
        let umol = try CreatinineClearance(ageYears: 60, weightKilograms: 70, creatinineMicromolesPerLiter: 88.4, sex: .male)
        XCTAssertEqual(mg.value, umol.value, accuracy: 1e-9)
    }

    func testRejectsMilligramsPassedAsMicromoles() {
        // 10 mg/dL gives 7.8 mL/min. Read as 10 µmol/L it would give 688 mL/min.
        XCTAssertThrowsError(try CreatinineClearance(ageYears: 60, weightKilograms: 70, creatinineMicromolesPerLiter: 10, sex: .male))
        XCTAssertThrowsError(try CreatinineClearance(ageYears: 60, weightKilograms: 70, creatinineMicromolesPerLiter: 20, sex: .male))
    }

    func testRejectsPoundsAndBadInput() {
        XCTAssertThrowsError(try CreatinineClearance(ageYears: 60, weightKilograms: 500, creatinineMgPerDeciliter: 1, sex: .male))
        XCTAssertThrowsError(try CreatinineClearance(ageYears: 10, weightKilograms: 30, creatinineMgPerDeciliter: 0.5, sex: .male))
    }
}

final class CURB65Tests: XCTestCase {
    func testZeroAndFive() throws {
        let none = try CURB65(confusion: false, ureaMillimolesPerLiter: 5, respiratoryRate: 16, systolic: 120, diastolic: 80, ageYears: 40)
        XCTAssertEqual(none.score, 0)
        XCTAssertEqual(none.riskGroup, .low)

        let all = try CURB65(confusion: true, ureaMillimolesPerLiter: 12, respiratoryRate: 32, systolic: 85, diastolic: 50, ageYears: 80)
        XCTAssertEqual(all.score, 5)
        XCTAssertEqual(all.riskGroup, .high)
    }

    func testThresholdsAreStrictWhereThePaperIsStrict() throws {
        // Urea exactly 7 does not score (> 7); RR exactly 30 does (≥ 30);
        // diastolic exactly 60 does (≤ 60); age exactly 65 does (≥ 65).
        let edge = try CURB65(confusion: false, ureaMillimolesPerLiter: 7, respiratoryRate: 30, systolic: 120, diastolic: 60, ageYears: 65)
        XCTAssertEqual(edge.score, 3)
        XCTAssertEqual(edge.riskGroup, .high)

        let systolicOnly = try CURB65(confusion: false, ureaMillimolesPerLiter: 5, respiratoryRate: 16, systolic: 89, diastolic: 70, ageYears: 40)
        XCTAssertEqual(systolicOnly.score, 1)
        let twoPoints = try CURB65(confusion: true, ureaMillimolesPerLiter: 7.1, respiratoryRate: 16, systolic: 120, diastolic: 80, ageYears: 40)
        XCTAssertEqual(twoPoints.riskGroup, .moderate)
    }

    func testRejectsZeroRespiratoryRate() {
        // 0 is usually a missing value; scoring it would hide a point.
        XCTAssertThrowsError(try CURB65(confusion: false, ureaMillimolesPerLiter: 8, respiratoryRate: 0, systolic: 120, diastolic: 80, ageYears: 40))
    }

    func testRejectsSwappedBloodPressure() throws {
        XCTAssertThrowsError(try CURB65(confusion: false, ureaMillimolesPerLiter: 5, respiratoryRate: 16, systolic: 72, diastolic: 118, ageYears: 70))
        XCTAssertEqual(try CURB65(confusion: false, ureaMillimolesPerLiter: 5, respiratoryRate: 16, systolic: 118, diastolic: 72, ageYears: 70).score, 1)
    }

    func testRejectsBUNPassedAsUrea() {
        // BUN 150 mg/dL by mistake is outside the plausible urea range.
        XCTAssertThrowsError(try CURB65(confusion: false, ureaMillimolesPerLiter: 150, respiratoryRate: 16, systolic: 120, diastolic: 80, ageYears: 40))
    }
}

final class WellsPulmonaryEmbolismTests: XCTestCase {
    func testScoresAndTiers() {
        XCTAssertEqual(WellsPulmonaryEmbolism().score, 0)
        XCTAssertEqual(WellsPulmonaryEmbolism().threeTier, .low)
        XCTAssertEqual(WellsPulmonaryEmbolism().twoTier, .unlikely)

        // Heart rate + hemoptysis = 2.5 → moderate, unlikely
        let moderate = WellsPulmonaryEmbolism(heartRateOver100: true, hemoptysis: true)
        XCTAssertEqual(moderate.score, 2.5)
        XCTAssertEqual(moderate.threeTier, .moderate)
        XCTAssertEqual(moderate.twoTier, .unlikely)

        // DVT signs + PE most likely = 6 → moderate (≤ 6), but likely (> 4)
        let six = WellsPulmonaryEmbolism(clinicalSignsOfDVT: true, peMostLikelyDiagnosis: true)
        XCTAssertEqual(six.score, 6)
        XCTAssertEqual(six.threeTier, .moderate)
        XCTAssertEqual(six.twoTier, .likely)

        // Add heart rate → 7.5 → high
        let high = WellsPulmonaryEmbolism(clinicalSignsOfDVT: true, peMostLikelyDiagnosis: true, heartRateOver100: true)
        XCTAssertEqual(high.threeTier, .high)
    }

    func testBoundaryAtFour() {
        // 3 + 1 = 4.0 → unlikely (≤ 4)
        XCTAssertEqual(WellsPulmonaryEmbolism(clinicalSignsOfDVT: true, malignancy: true).twoTier, .unlikely)
        // 3 + 1.5 = 4.5 → likely
        XCTAssertEqual(WellsPulmonaryEmbolism(clinicalSignsOfDVT: true, previousDVTOrPE: true).twoTier, .likely)
    }

    func testMaximum() {
        let all = WellsPulmonaryEmbolism(
            clinicalSignsOfDVT: true, peMostLikelyDiagnosis: true, heartRateOver100: true,
            immobilizationOrRecentSurgery: true, previousDVTOrPE: true, hemoptysis: true, malignancy: true
        )
        XCTAssertEqual(all.score, 12.5)
    }
}

final class QuickSOFATests: XCTestCase {
    func testThresholds() throws {
        XCTAssertEqual(try QuickSOFA(respiratoryRate: 21, alteredMentation: false, systolic: 101).score, 0)
        XCTAssertEqual(try QuickSOFA(respiratoryRate: 22, alteredMentation: false, systolic: 100).score, 2)
        XCTAssertTrue(try QuickSOFA(respiratoryRate: 22, alteredMentation: false, systolic: 100).isPositive)
        XCTAssertFalse(try QuickSOFA(respiratoryRate: 16, alteredMentation: true, systolic: 120).isPositive)
        XCTAssertEqual(try QuickSOFA(respiratoryRate: 30, alteredMentation: true, systolic: 80).score, 3)
    }

    func testRejectsZeroRespiratoryRate() {
        // 0 is usually a missing value; scoring it would hide a point.
        XCTAssertThrowsError(try QuickSOFA(respiratoryRate: 0, alteredMentation: true, systolic: 120))
    }

    func testRejectsNonFinite() {
        XCTAssertThrowsError(try QuickSOFA(respiratoryRate: .infinity, alteredMentation: false, systolic: 120))
    }
}

final class AnionGapTests: XCTestCase {
    func testReferenceValues() throws {
        // 140 − (104 + 24) = 12; with albumin 4.0 the correction adds nothing
        let normal = try AnionGap(sodium: 140, chloride: 104, bicarbonate: 24)
        XCTAssertEqual(normal.value, 12, accuracy: 1e-9)
        XCTAssertEqual(try normal.albuminCorrected(albuminGramsPerDeciliter: 4.0), 12, accuracy: 1e-9)

        // 140 − (100 + 10) = 30; albumin 2.0 → 30 + 2.5 × 2 = 35
        let high = try AnionGap(sodium: 140, chloride: 100, bicarbonate: 10)
        XCTAssertEqual(high.value, 30, accuracy: 1e-9)
        XCTAssertEqual(try high.albuminCorrected(albuminGramsPerDeciliter: 2.0), 35, accuracy: 1e-9)

        // A "normal" gap of 15 with albumin 3.0 → 17.5
        let masked = try AnionGap(sodium: 135, chloride: 98, bicarbonate: 22)
        XCTAssertEqual(try masked.albuminCorrected(albuminGramsPerDeciliter: 3.0), 17.5, accuracy: 1e-9)
    }

    func testRejectsAlbuminInGramsPerLiter() throws {
        let gap = try AnionGap(sodium: 140, chloride: 104, bicarbonate: 24)
        XCTAssertThrowsError(try gap.albuminCorrected(albuminGramsPerDeciliter: 35))
    }
}
