/// Quick SOFA (qSOFA) bedside score from the Sepsis-3 definitions.
///
/// One point each for respiratory rate ≥ 22/min, altered mentation, and
/// systolic blood pressure ≤ 100 mmHg. A score of 2 or more identifies adults
/// with suspected infection who are at higher risk of poor outcomes.
///
/// qSOFA is a prompt to look further, not a diagnostic test for sepsis.
public struct QuickSOFA: Sendable, Hashable {
    public static let citation = Citation(
        text: "Seymour CW, Liu VX, Iwashyna TJ, et al. Assessment of clinical criteria "
            + "for sepsis: for the Third International Consensus Definitions for "
            + "Sepsis and Septic Shock (Sepsis-3). JAMA. 2016;315(8):762-774.",
        doi: "10.1001/jama.2016.0288"
    )

    public let respiratoryRate: Double
    public let alteredMentation: Bool
    public let systolic: Double

    /// - Throws: ``ClinicalKitError`` if a number is not finite or implausible
    ///   (including a respiratory rate of 0, usually a missing value).
    public init(respiratoryRate: Double, alteredMentation: Bool, systolic: Double) throws {
        try validate(respiratoryRate, "respiratoryRate", in: 1...80)
        try validate(systolic, "systolic", in: 30...300)
        self.respiratoryRate = respiratoryRate
        self.alteredMentation = alteredMentation
        self.systolic = systolic
    }

    /// Score from 0 to 3.
    public var score: Int {
        (respiratoryRate >= 22 ? 1 : 0)
            + (alteredMentation ? 1 : 0)
            + (systolic <= 100 ? 1 : 0)
    }

    /// `true` when the score is 2 or more.
    public var isPositive: Bool { score >= 2 }
}
