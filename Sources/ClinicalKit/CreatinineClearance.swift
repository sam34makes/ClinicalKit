/// Estimated creatinine clearance with the Cockcroft-Gault equation.
///
/// ```
/// CrCl (mL/min) = (140 − age) × weight (kg) / (72 × Scr (mg/dL)) × 0.85 [if female]
/// ```
///
/// Still widely used for drug dosing, because many drug labels were written
/// with Cockcroft-Gault. The original equation uses actual body weight; some
/// institutions use ideal or adjusted body weight in obesity, so pass the
/// weight your protocol requires. Not valid in unstable kidney function.
public struct CreatinineClearance: Sendable, Hashable {
    public static let citation = Citation(
        text: "Cockcroft DW, Gault MH. Prediction of creatinine clearance from serum "
            + "creatinine. Nephron. 1976;16(1):31-41.",
        doi: "10.1159/000180580"
    )

    public static let ageRange: ClosedRange<Double> = 18...120          // years
    public static let weightRange: ClosedRange<Double> = 20...400       // kg
    public static let creatinineRange: ClosedRange<Double> = 0.1...20  // mg/dL

    /// Creatinine clearance in mL/min, unrounded.
    public let value: Double

    /// - Throws: ``ClinicalKitError`` if an input is not finite or is outside its
    ///   supported range.
    public init(ageYears: Double, weightKilograms: Double, creatinineMgPerDeciliter scr: Double, sex: Sex) throws {
        try validate(ageYears, "ageYears", in: Self.ageRange)
        try validate(weightKilograms, "weightKilograms", in: Self.weightRange)
        try validate(scr, "creatinineMgPerDeciliter", in: Self.creatinineRange)
        var result = (140 - ageYears) * weightKilograms / (72 * scr)
        if sex == .female { result *= 0.85 }
        value = result
    }

    /// Same calculation with serum creatinine in µmol/L, accepted in
    /// ``EstimatedGFR/creatinineMicromolesRange`` so that mg/dL values are rejected.
    public init(ageYears: Double, weightKilograms: Double, creatinineMicromolesPerLiter scr: Double, sex: Sex) throws {
        try validate(scr, "creatinineMicromolesPerLiter", in: EstimatedGFR.creatinineMicromolesRange)
        try self.init(
            ageYears: ageYears,
            weightKilograms: weightKilograms,
            creatinineMgPerDeciliter: scr / EstimatedGFR.micromolesPerMilligramPerDeciliter,
            sex: sex
        )
    }
}
