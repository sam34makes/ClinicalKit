// ClinicalKit is for education and prototyping. It is not a medical device and
// must not be used to make clinical decisions. See README.md.

/// Biological sex as used by the published equations in this package.
///
/// Some formulas (for example CKD-EPI 2021) were derived with sex-specific
/// coefficients. This type exists only to select those coefficients.
public enum Sex: String, Sendable, CaseIterable, Codable {
    case female
    case male
}

/// A literature reference for a calculator or a classification.
public struct Citation: Sendable, Hashable {
    /// Human-readable reference, in a short journal style.
    public let text: String
    /// Digital Object Identifier, when one exists.
    public let doi: String?

    public init(text: String, doi: String?) {
        self.text = text
        self.doi = doi
    }

    /// A resolvable link for the DOI, if there is one.
    public var url: String? { doi.map { "https://doi.org/\($0)" } }
}

/// Errors thrown when an input is outside the range a formula was designed for.
public enum ClinicalKitError: Error, Equatable, Sendable {
    /// `parameter` was `value`, but the calculator accepts only `validRange`.
    case outOfRange(parameter: String, value: Double, validRange: ClosedRange<Double>)
    /// `parameter` was not a finite number (NaN or infinity).
    case notFinite(parameter: String)
}

extension ClinicalKitError: CustomStringConvertible {
    public var description: String {
        switch self {
        case let .outOfRange(parameter, value, range):
            return "\(parameter) = \(value) is outside the supported range "
                + "\(range.lowerBound)...\(range.upperBound)."
        case let .notFinite(parameter):
            return "\(parameter) must be a finite number."
        }
    }
}

/// Validates that `value` is finite and inside `range`.
@inlinable
func validate(_ value: Double, _ parameter: String, in range: ClosedRange<Double>) throws {
    guard value.isFinite else { throw ClinicalKitError.notFinite(parameter: parameter) }
    guard range.contains(value) else {
        throw ClinicalKitError.outOfRange(parameter: parameter, value: value, validRange: range)
    }
}
