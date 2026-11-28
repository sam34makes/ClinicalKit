/// Stroke-risk scores for atrial fibrillation: CHA₂DS₂-VASc and CHA₂DS₂-VA.
///
/// | Risk factor                                   | Points |
/// |-----------------------------------------------|--------|
/// | Congestive heart failure                      | 1      |
/// | Hypertension                                  | 1      |
/// | Age ≥ 75                                      | 2      |
/// | Diabetes mellitus                             | 1      |
/// | Prior stroke, TIA or thromboembolism          | 2      |
/// | Vascular disease (MI, PAD, aortic plaque)     | 1      |
/// | Age 65–74                                     | 1      |
/// | Sex category female (CHA₂DS₂-VASc only)       | 1      |
///
/// The 2024 ESC atrial fibrillation guidelines recommend CHA₂DS₂-VA, which drops
/// the sex point. Both are provided so apps can show whichever their users expect.
public struct StrokeRiskScore: Sendable, Hashable {
    public static let citation = Citation(
        text: "Lip GYH, Nieuwlaat R, Pisters R, Lane DA, Crijns HJGM. Refining clinical "
            + "risk stratification for predicting stroke and thromboembolism in atrial "
            + "fibrillation using a novel risk factor-based approach: the Euro Heart "
            + "Survey on atrial fibrillation. Chest. 2010;137(2):263-272.",
        doi: "10.1378/chest.09-1584"
    )

    public static let vaCitation = Citation(
        text: "Van Gelder IC, Rienstra M, Bunting KV, et al. 2024 ESC Guidelines for the "
            + "management of atrial fibrillation. Eur Heart J. 2024;45(36):3314-3414.",
        doi: "10.1093/eurheartj/ehae176"
    )

    public static let ageRange: ClosedRange<Double> = 18...120

    public let ageYears: Double
    public let sex: Sex
    public let congestiveHeartFailure: Bool
    public let hypertension: Bool
    public let diabetes: Bool
    public let priorStrokeOrTIAOrThromboembolism: Bool
    public let vascularDisease: Bool

    /// - Throws: ``ClinicalKitError`` if `ageYears` is not finite or is outside 18...120.
    public init(
        ageYears: Double,
        sex: Sex,
        congestiveHeartFailure: Bool = false,
        hypertension: Bool = false,
        diabetes: Bool = false,
        priorStrokeOrTIAOrThromboembolism: Bool = false,
        vascularDisease: Bool = false
    ) throws {
        try validate(ageYears, "ageYears", in: Self.ageRange)
        self.ageYears = ageYears
        self.sex = sex
        self.congestiveHeartFailure = congestiveHeartFailure
        self.hypertension = hypertension
        self.diabetes = diabetes
        self.priorStrokeOrTIAOrThromboembolism = priorStrokeOrTIAOrThromboembolism
        self.vascularDisease = vascularDisease
    }

    private var agePoints: Int {
        if ageYears >= 75 { return 2 }
        if ageYears >= 65 { return 1 }
        return 0
    }

    /// CHA₂DS₂-VA score (0–8): CHA₂DS₂-VASc without the sex point.
    public var chadsVA: Int {
        (congestiveHeartFailure ? 1 : 0)
            + (hypertension ? 1 : 0)
            + agePoints
            + (diabetes ? 1 : 0)
            + (priorStrokeOrTIAOrThromboembolism ? 2 : 0)
            + (vascularDisease ? 1 : 0)
    }

    /// CHA₂DS₂-VASc score (0–9).
    public var chadsVASc: Int { chadsVA + (sex == .female ? 1 : 0) }
}
