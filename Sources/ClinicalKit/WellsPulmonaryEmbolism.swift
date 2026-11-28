/// Wells score for pulmonary embolism (PE).
///
/// | Criterion                                                 | Points |
/// |-----------------------------------------------------------|--------|
/// | Clinical signs and symptoms of deep vein thrombosis       | 3.0    |
/// | PE is the most likely diagnosis (alternative less likely) | 3.0    |
/// | Heart rate > 100 bpm                                      | 1.5    |
/// | Immobilisation ≥ 3 days or surgery in the previous 4 weeks| 1.5    |
/// | Previous DVT or PE                                        | 1.5    |
/// | Haemoptysis                                               | 1.0    |
/// | Malignancy (treatment within 6 months or palliative)      | 1.0    |
///
/// Both interpretations from the original paper are provided: three tiers
/// (low < 2, moderate 2–6, high > 6) and two tiers (PE unlikely ≤ 4, likely > 4).
public struct WellsPulmonaryEmbolism: Sendable, Hashable {
    public enum ThreeTier: String, Sendable, CaseIterable {
        case low       // < 2
        case moderate  // 2–6
        case high      // > 6
    }

    public enum TwoTier: String, Sendable, CaseIterable {
        case unlikely  // ≤ 4
        case likely    // > 4
    }

    public static let citation = Citation(
        text: "Wells PS, Anderson DR, Rodger M, et al. Derivation of a simple clinical "
            + "model to categorize patients probability of pulmonary embolism: "
            + "increasing the models utility with the SimpliRED D-dimer. Thromb "
            + "Haemost. 2000;83(3):416-420.",
        doi: "10.1055/s-0037-1613830"
    )

    public let clinicalSignsOfDVT: Bool
    public let peMostLikelyDiagnosis: Bool
    public let heartRateOver100: Bool
    public let immobilizationOrRecentSurgery: Bool
    public let previousDVTOrPE: Bool
    public let hemoptysis: Bool
    public let malignancy: Bool

    public init(
        clinicalSignsOfDVT: Bool = false,
        peMostLikelyDiagnosis: Bool = false,
        heartRateOver100: Bool = false,
        immobilizationOrRecentSurgery: Bool = false,
        previousDVTOrPE: Bool = false,
        hemoptysis: Bool = false,
        malignancy: Bool = false
    ) {
        self.clinicalSignsOfDVT = clinicalSignsOfDVT
        self.peMostLikelyDiagnosis = peMostLikelyDiagnosis
        self.heartRateOver100 = heartRateOver100
        self.immobilizationOrRecentSurgery = immobilizationOrRecentSurgery
        self.previousDVTOrPE = previousDVTOrPE
        self.hemoptysis = hemoptysis
        self.malignancy = malignancy
    }

    /// Score from 0 to 12.5, in steps of 0.5.
    public var score: Double {
        (clinicalSignsOfDVT ? 3 : 0)
            + (peMostLikelyDiagnosis ? 3 : 0)
            + (heartRateOver100 ? 1.5 : 0)
            + (immobilizationOrRecentSurgery ? 1.5 : 0)
            + (previousDVTOrPE ? 1.5 : 0)
            + (hemoptysis ? 1 : 0)
            + (malignancy ? 1 : 0)
    }

    public var threeTier: ThreeTier {
        if score < 2 { return .low }
        if score <= 6 { return .moderate }
        return .high
    }

    public var twoTier: TwoTier { score <= 4 ? .unlikely : .likely }
}
