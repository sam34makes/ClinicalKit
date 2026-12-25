/// Glasgow Coma Scale (GCS): eye, verbal and motor responses.
///
/// Total score ranges from 3 to 15. Report the components as well as the total
/// (for example "E3 V4 M6 = 13"), because the same total can describe very
/// different patients.
///
/// `none` (1 point) means the response was tested and absent. If a component
/// cannot be tested, for example speech in an intubated patient, do not enter
/// `none` and do not report a total: see the "not testable" advice at
/// https://www.glasgowcomascale.org/faq/. This type cannot record that case.
public struct GlasgowComaScale: Sendable, Hashable {
    /// Best eye response (E), 1–4.
    public enum Eye: Int, Sendable, CaseIterable {
        case none = 1
        case toPressure = 2
        case toSound = 3
        case spontaneous = 4
    }

    /// Best verbal response (V), 1–5.
    public enum Verbal: Int, Sendable, CaseIterable {
        case none = 1
        case sounds = 2
        case words = 3
        case confused = 4
        case oriented = 5
    }

    /// Best motor response (M), 1–6.
    public enum Motor: Int, Sendable, CaseIterable {
        case none = 1
        case abnormalExtension = 2
        case abnormalFlexion = 3
        case normalFlexion = 4
        case localising = 5
        case obeysCommands = 6
    }

    /// Conventional severity bands for head injury.
    public enum Severity: String, Sendable, CaseIterable {
        case severe    // 3–8
        case moderate  // 9–12
        case mild      // 13–15
    }

    public static let citation = Citation(
        text: "Teasdale G, Jennett B. Assessment of coma and impaired consciousness. "
            + "A practical scale. Lancet. 1974;2(7872):81-84.",
        doi: "10.1016/S0140-6736(74)91639-0"
    )

    public let eye: Eye
    public let verbal: Verbal
    public let motor: Motor

    public init(eye: Eye, verbal: Verbal, motor: Motor) {
        self.eye = eye
        self.verbal = verbal
        self.motor = motor
    }

    /// Total score, 3–15.
    public var total: Int { eye.rawValue + verbal.rawValue + motor.rawValue }

    /// Severity band for the total score.
    public var severity: Severity {
        switch total {
        case ...8: return .severe
        case ...12: return .moderate
        default: return .mild
        }
    }

    /// Component notation, for example `"E3 V4 M6"`.
    public var notation: String { "E\(eye.rawValue) V\(verbal.rawValue) M\(motor.rawValue)" }
}
