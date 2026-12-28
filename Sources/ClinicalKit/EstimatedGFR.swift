import Foundation

/// Estimated glomerular filtration rate using the race-free CKD-EPI 2021
/// creatinine equation, with the KDIGO GFR category.
///
/// ```
/// eGFR = 142 × min(Scr/κ, 1)^α × max(Scr/κ, 1)^−1.200 × 0.9938^age × 1.012 [if female]
/// κ = 0.7 (female) or 0.9 (male)
/// α = −0.241 (female) or −0.302 (male)
/// ```
///
/// Result unit: mL/min/1.73 m². Valid for adults (18 years and older) with stable
/// kidney function; it is not valid in acute kidney injury.
public struct EstimatedGFR: Sendable, Hashable {
    /// KDIGO 2012 GFR categories.
    public enum Stage: String, Sendable, CaseIterable {
        case g1   // ≥ 90  Normal or high
        case g2   // 60–89 Mildly decreased
        case g3a  // 45–59 Mildly to moderately decreased
        case g3b  // 30–44 Moderately to severely decreased
        case g4   // 15–29 Severely decreased
        case g5   // < 15  Kidney failure
    }

    public static let citation = Citation(
        text: "Inker LA, Eneanya ND, Coresh J, et al. New creatinine- and cystatin "
            + "C–based equations to estimate GFR without race. N Engl J Med. "
            + "2021;385(19):1737-1749.",
        doi: "10.1056/NEJMoa2102953"
    )

    public static let stagingCitation = Citation(
        text: "Kidney Disease: Improving Global Outcomes (KDIGO) CKD Work Group. "
            + "KDIGO 2012 Clinical Practice Guideline for the Evaluation and "
            + "Management of Chronic Kidney Disease. Kidney Int Suppl. 2013;3(1):1-150.",
        doi: nil
    )

    public static let ageRange: ClosedRange<Double> = 18...120          // years
    public static let creatinineRange: ClosedRange<Double> = 0.1...20  // mg/dL

    /// Accepted creatinine in µmol/L. It starts above 20 so that it never overlaps
    /// ``creatinineRange``: a mg/dL value passed as µmol/L would otherwise look like
    /// excellent kidney function (10 mg/dL is kidney failure, 10 µmol/L is not).
    public static let creatinineMicromolesRange: ClosedRange<Double> = 21...1768

    /// Conversion factor: 1 mg/dL of creatinine = 88.4 µmol/L.
    public static let micromolesPerMilligramPerDeciliter = 88.4

    /// eGFR in mL/min/1.73 m², unrounded.
    public let value: Double

    /// Computes eGFR with CKD-EPI 2021 from serum creatinine in mg/dL.
    ///
    /// - Throws: ``ClinicalKitError`` if age or creatinine is not finite or is
    ///   outside the supported ranges.
    public init(creatinineMgPerDeciliter scr: Double, ageYears age: Double, sex: Sex) throws {
        try validate(scr, "creatinineMgPerDeciliter", in: Self.creatinineRange)
        try validate(age, "ageYears", in: Self.ageRange)

        let kappa = sex == .female ? 0.7 : 0.9
        let alpha = sex == .female ? -0.241 : -0.302
        let ratio = scr / kappa
        var result = 142
            * pow(min(ratio, 1), alpha)
            * pow(max(ratio, 1), -1.200)
            * pow(0.9938, age)
        if sex == .female { result *= 1.012 }
        value = result
    }

    /// Computes eGFR with CKD-EPI 2021 from serum creatinine in µmol/L.
    ///
    /// - Throws: ``ClinicalKitError`` if age or creatinine is not finite or is
    ///   outside the supported ranges (for example creatinine given in mg/dL).
    public init(creatinineMicromolesPerLiter scr: Double, ageYears age: Double, sex: Sex) throws {
        try validate(scr, "creatinineMicromolesPerLiter", in: Self.creatinineMicromolesRange)
        try self.init(
            creatinineMgPerDeciliter: scr / Self.micromolesPerMilligramPerDeciliter,
            ageYears: age,
            sex: sex
        )
    }

    /// eGFR rounded to the nearest whole number, as laboratories report it.
    public var reportedValue: Int { Int(value.rounded()) }

    /// KDIGO GFR category, based on the reported (rounded) value.
    public var stage: Stage {
        switch reportedValue {
        case 90...: return .g1
        case 60...: return .g2
        case 45...: return .g3a
        case 30...: return .g3b
        case 15...: return .g4
        default: return .g5
        }
    }
}
