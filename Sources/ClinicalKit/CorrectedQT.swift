import Foundation

/// Heart-rate–corrected QT interval (QTc) with three common formulas.
///
/// The RR interval is derived from heart rate: `RR (s) = 60 / heart rate (bpm)`.
///
/// | Formula     | Equation (QT and QTc in ms, RR in s)  |
/// |-------------|---------------------------------------|
/// | Bazett      | `QT / √RR`                            |
/// | Fridericia  | `QT / ∛RR`                            |
/// | Framingham  | `QT + 154 × (1 − RR)`                 |
///
/// Bazett over-corrects at high heart rates and under-corrects at low ones;
/// Fridericia and Framingham are generally preferred when the rate is outside
/// roughly 60–100 bpm. No "prolonged" threshold is provided, because cut-offs
/// differ by sex, guideline and clinical context.
public struct CorrectedQT: Sendable, Hashable {
    public static let bazettCitation = Citation(
        text: "Bazett HC. An analysis of the time-relations of electrocardiograms. "
            + "Heart. 1920;7:353-370. Reprinted in: Ann Noninvasive Electrocardiol. "
            + "1997;2(2):177-194.",
        doi: "10.1111/j.1542-474X.1997.tb00325.x"
    )

    public static let fridericiaCitation = Citation(
        text: "Fridericia LS. Die Systolendauer im Elektrokardiogramm bei normalen "
            + "Menschen und bei Herzkranken. Acta Med Scand. 1920;53:469-486. English "
            + "translation in: Ann Noninvasive Electrocardiol. 2003;8(4):343-351.",
        doi: "10.1046/j.1542-474X.2003.08413.x"
    )

    public static let framinghamCitation = Citation(
        text: "Sagie A, Larson MG, Goldberg RJ, Bengtson JR, Levy D. An improved method "
            + "for adjusting the QT interval for heart rate (the Framingham Heart "
            + "Study). Am J Cardiol. 1992;70(7):797-801.",
        doi: "10.1016/0002-9149(92)90562-D"
    )

    public static let qtRange: ClosedRange<Double> = 200...700         // ms
    public static let heartRateRange: ClosedRange<Double> = 30...220   // bpm

    /// Measured QT interval in milliseconds.
    public let qtMilliseconds: Double
    /// Heart rate in beats per minute.
    public let heartRate: Double

    /// - Throws: ``ClinicalKitError`` if QT or heart rate is not finite or is
    ///   outside the supported range (for example QT entered in seconds).
    public init(qtMilliseconds: Double, heartRate: Double) throws {
        try validate(qtMilliseconds, "qtMilliseconds", in: Self.qtRange)
        try validate(heartRate, "heartRate", in: Self.heartRateRange)
        self.qtMilliseconds = qtMilliseconds
        self.heartRate = heartRate
    }

    /// RR interval in seconds.
    public var rrSeconds: Double { 60 / heartRate }

    /// QTc by Bazett, in milliseconds.
    public var bazett: Double { qtMilliseconds / rrSeconds.squareRoot() }

    /// QTc by Fridericia, in milliseconds.
    public var fridericia: Double { qtMilliseconds / cbrt(rrSeconds) }

    /// QTc by the Framingham linear formula, in milliseconds.
    public var framingham: Double { qtMilliseconds + 154 * (1 - rrSeconds) }
}
