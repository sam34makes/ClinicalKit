/// Mean arterial pressure (MAP), estimated from a cuff blood pressure.
///
/// `MAP ≈ (SBP + 2 × DBP) / 3`
///
/// This bedside approximation assumes a normal heart rate; it becomes less
/// accurate at high heart rates.
public struct MeanArterialPressure: Sendable, Hashable {
    /// Textbook source for the one-third pulse pressure approximation,
    /// `MAP ≈ DBP + ⅓ × (SBP − DBP)`, which equals `(SBP + 2 × DBP) / 3`.
    public static let citation = Citation(
        text: "Klabunde RE. Cardiovascular Physiology Concepts. 3rd ed. "
            + "Philadelphia: Wolters Kluwer; 2021. Chapter 5, Arterial blood pressure.",
        doi: nil
    )

    public static let systolicRange: ClosedRange<Double> = 40...300   // mmHg
    public static let diastolicRange: ClosedRange<Double> = 20...200  // mmHg

    /// MAP in mmHg, unrounded.
    public let value: Double

    /// - Throws: ``ClinicalKitError`` if a pressure is not finite, is outside the
    ///   supported range, or if diastolic is higher than systolic.
    public init(systolic: Double, diastolic: Double) throws {
        try validate(systolic, "systolic", in: Self.systolicRange)
        try validate(diastolic, "diastolic", in: Self.diastolicRange)
        guard diastolic <= systolic else {
            throw ClinicalKitError.outOfRange(
                parameter: "diastolic", value: diastolic, validRange: Self.diastolicRange.lowerBound...systolic
            )
        }
        value = (systolic + 2 * diastolic) / 3
    }
}
