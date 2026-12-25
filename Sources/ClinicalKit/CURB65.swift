/// CURB-65 severity score for community-acquired pneumonia.
///
/// One point each for:
///
/// | Letter | Criterion                                             |
/// |--------|-------------------------------------------------------|
/// | C      | New confusion                                         |
/// | U      | Urea > 7 mmol/L                                       |
/// | R      | Respiratory rate ≥ 30/min                             |
/// | B      | Systolic BP < 90 mmHg **or** diastolic BP ≤ 60 mmHg   |
/// | 65     | Age ≥ 65 years                                        |
///
/// Urea here is serum urea in mmol/L. To convert blood urea nitrogen:
/// `urea (mmol/L) = BUN (mg/dL) × 0.357`.
public struct CURB65: Sendable, Hashable {
    /// Risk groups from the derivation study.
    public enum RiskGroup: String, Sendable, CaseIterable {
        case low       // 0–1
        case moderate  // 2
        case high      // 3–5
    }

    public static let citation = Citation(
        text: "Lim WS, van der Eerden MM, Laing R, et al. Defining community acquired "
            + "pneumonia severity on presentation to hospital: an international "
            + "derivation and validation study. Thorax. 2003;58(5):377-382.",
        doi: "10.1136/thorax.58.5.377"
    )

    public let confusion: Bool
    public let ureaMillimolesPerLiter: Double
    public let respiratoryRate: Double
    public let systolic: Double
    public let diastolic: Double
    public let ageYears: Double

    /// - Throws: ``ClinicalKitError`` if a number is not finite or is outside a
    ///   plausible range (which usually means a unit mix-up or a missing value
    ///   sent as 0), or if diastolic is higher than systolic.
    public init(
        confusion: Bool,
        ureaMillimolesPerLiter: Double,
        respiratoryRate: Double,
        systolic: Double,
        diastolic: Double,
        ageYears: Double
    ) throws {
        try validate(ureaMillimolesPerLiter, "ureaMillimolesPerLiter", in: 0.5...100)
        try validate(respiratoryRate, "respiratoryRate", in: 1...80)
        try validate(systolic, "systolic", in: 30...300)
        try validate(diastolic, "diastolic", in: 10...200)
        guard diastolic <= systolic else {
            throw ClinicalKitError.outOfRange(
                parameter: "diastolic", value: diastolic, validRange: 10...systolic
            )
        }
        try validate(ageYears, "ageYears", in: 18...120)
        self.confusion = confusion
        self.ureaMillimolesPerLiter = ureaMillimolesPerLiter
        self.respiratoryRate = respiratoryRate
        self.systolic = systolic
        self.diastolic = diastolic
        self.ageYears = ageYears
    }

    /// Score from 0 to 5.
    public var score: Int {
        (confusion ? 1 : 0)
            + (ureaMillimolesPerLiter > 7 ? 1 : 0)
            + (respiratoryRate >= 30 ? 1 : 0)
            + (systolic < 90 || diastolic <= 60 ? 1 : 0)
            + (ageYears >= 65 ? 1 : 0)
    }

    public var riskGroup: RiskGroup {
        switch score {
        case ...1: return .low
        case 2: return .moderate
        default: return .high
        }
    }
}
