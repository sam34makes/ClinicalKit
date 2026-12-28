/// Body mass index (BMI) for adults, with the WHO classification.
///
/// `BMI = weight (kg) / height (m)²`
///
/// The WHO cut-offs apply to adults aged 18 and over. They are not valid for
/// children and adolescents, who need age- and sex-specific percentiles.
public struct BodyMassIndex: Sendable, Hashable {
    /// WHO adult BMI categories.
    public enum Category: String, Sendable, CaseIterable {
        case underweight        // < 18.5
        case normal             // 18.5 – < 25
        case overweight         // 25 – < 30
        case obesityClassI      // 30 – < 35
        case obesityClassII     // 35 – < 40
        case obesityClassIII    // ≥ 40
    }

    public static let citation = Citation(
        text: "World Health Organization. Obesity: preventing and managing the global "
            + "epidemic. WHO Technical Report Series 894. Geneva: WHO; 2000.",
        doi: nil
    )

    /// Supported input ranges. Values outside them are almost always unit errors.
    public static let weightRange: ClosedRange<Double> = 20...400   // kg
    public static let heightRange: ClosedRange<Double> = 1.0...2.5  // m

    /// BMI in kg/m², unrounded.
    public let value: Double

    /// Creates a BMI from weight in kilograms and height in meters.
    ///
    /// - Throws: ``ClinicalKitError`` if an input is not finite or is outside
    ///   ``weightRange`` / ``heightRange`` (for example, height given in centimeters).
    public init(weightKilograms: Double, heightMeters: Double) throws {
        try validate(weightKilograms, "weightKilograms", in: Self.weightRange)
        try validate(heightMeters, "heightMeters", in: Self.heightRange)
        value = weightKilograms / (heightMeters * heightMeters)
    }

    /// The WHO adult category for this BMI.
    public var category: Category {
        // 64 kg at 1.60 m is exactly 25, but Double gives 24.999999999999996.
        // Removing that error keeps exact cut-offs in the right category.
        let exact = (value * 1e9).rounded() / 1e9
        switch exact {
        case ..<18.5: return .underweight
        case ..<25: return .normal
        case ..<30: return .overweight
        case ..<35: return .obesityClassI
        case ..<40: return .obesityClassII
        default: return .obesityClassIII
        }
    }
}
