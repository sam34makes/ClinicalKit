# Contributing

Thank you for helping. Because these are medical formulas, accuracy matters
more than speed.

## Reporting a wrong result

Open an issue with:

1. The calculator and the exact inputs
2. The result ClinicalKit gave
3. The result you expected, **and the source** (paper, guideline or an
   established calculator such as the NKF eGFR calculator)

Use invented patient data only. Never post real patient information.

## Adding or changing a calculator

1. Open an issue first so we can agree on the formula and its source.
2. Cite the original publication or the current guideline. Add it as a
   `Citation` on the type, with the DOI when one exists.
3. Add reference-value tests. Show how each expected value was obtained (a
   worked calculation in a comment, or a table from the paper).
4. Validate inputs: reject values that are not finite or that suggest a unit
   error.
5. Keep it dependency-free.
6. Run `swift test` and open a pull request that explains the change and the
   source. On a Mac the tests need the full Xcode app, because the Command Line
   Tools alone do not include XCTest.

AI-assisted contributions are welcome when the author has checked the formula
against the source and understands the change.
