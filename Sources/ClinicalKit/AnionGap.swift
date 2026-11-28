/// Serum anion gap, with optional correction for low albumin.
///
/// ```
/// AG = Na⁺ − (Cl⁻ + HCO₃⁻)                         (mmol/L)
/// AG corrected = AG + 2.5 × (4.0 − albumin g/dL)
/// ```
///
/// Hypoalbuminaemia lowers the measured anion gap and can hide a high-anion-gap
/// acidosis; the correction from Figge et al. adds back about 2.5 mmol/L for
/// each 1 g/dL fall in albumin below 4.0 g/dL. Reference ranges depend on the
/// laboratory analyser, so no "normal" range is built in.
public struct AnionGap: Sendable, Hashable {
    public static let correctionCitation = Citation(
        text: "Figge J, Jabor A, Kazda A, Fencl V. Anion gap and hypoalbuminemia. "
            + "Crit Care Med. 1998;26(11):1807-1810.",
        doi: "10.1097/00003246-199811000-00019"
    )

    public static let sodiumRange: ClosedRange<Double> = 100...200      // mmol/L
    public static let chlorideRange: ClosedRange<Double> = 50...160     // mmol/L
    public static let bicarbonateRange: ClosedRange<Double> = 1...60    // mmol/L
    public static let albuminRange: ClosedRange<Double> = 0.5...7       // g/dL

    /// Uncorrected anion gap in mmol/L.
    public let value: Double

    /// - Throws: ``ClinicalKitError`` if an electrolyte is not finite or is
    ///   outside its plausible range.
    public init(sodium: Double, chloride: Double, bicarbonate: Double) throws {
        try validate(sodium, "sodium", in: Self.sodiumRange)
        try validate(chloride, "chloride", in: Self.chlorideRange)
        try validate(bicarbonate, "bicarbonate", in: Self.bicarbonateRange)
        value = sodium - (chloride + bicarbonate)
    }

    /// Anion gap corrected for serum albumin given in g/dL.
    ///
    /// - Throws: ``ClinicalKitError`` if albumin is not finite or is outside
    ///   0.5...7 g/dL (values like 35 usually mean g/L was passed).
    public func albuminCorrected(albuminGramsPerDeciliter albumin: Double) throws -> Double {
        try validate(albumin, "albuminGramsPerDeciliter", in: Self.albuminRange)
        return value + 2.5 * (4.0 - albumin)
    }
}
