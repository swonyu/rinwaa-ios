import Foundation

/// A numbering *shape*, never evidence that a number is allocated, active, safe,
/// owned by a named party, or currently served by a particular carrier.
public enum SaudiNumberKind: String, CaseIterable, Equatable, Hashable, Sendable {
    case mobile
    case fixedLine
    case tollFree
    case unified
    case shortCode
}

public enum NumberParsingError: String, Error, Equatable, Sendable {
    case empty
    case unsupportedCharacters
    case unsupportedCountry
    case invalidLength
    case invalidPrefix
    case internationalTrunkPrefix
    case ambiguousInput
}

/// A strictly parsed Saudi numbering shape. Arabic-Indic and Persian digits
/// normalize to ASCII. No allocation, identity, carrier or safety lookup occurs.
///
/// `nationalDigits` includes the domestic trunk `0` for mobile and geographic
/// numbers. 800, 920 and supported national-only short codes have no added trunk.
///
/// Sources: CST National Numbering Plan (decision 523/1445) and the CST update
/// published by ITU on 31 August 2026. The app must continue to describe these
/// rules as syntax checks; ranges can be reserved and numbers can be ported.
public struct SaudiNumber: Equatable, Hashable, Sendable {
    public let nationalDigits: String
    public let e164: String?
    public let formattedNational: String
    public let formattedInternational: String?
    public let kind: SaudiNumberKind

    /// Deliberately limited to the national short codes considered in this
    /// prototype. This is not a comprehensive Saudi service-code directory.
    public static let supportedShortCodes: Set<String> = [
        "112", "911", "990", "992", "993", "994", "995", "996", "997", "998", "999"
    ]

    private static let geographicPrefixes: Set<String> = ["11", "12", "13", "14", "16", "17"]

    private init(significantDigits: String, kind: SaudiNumberKind) {
        self.kind = kind
        switch kind {
        case .mobile, .fixedLine:
            nationalDigits = "0" + significantDigits
            e164 = "+966" + significantDigits
            formattedNational = Self.group(nationalDigits, lengths: [3, 3, 4])
            formattedInternational = "+966 " + Self.group(significantDigits, lengths: [2, 3, 4])
        case .tollFree:
            nationalDigits = significantDigits
            e164 = "+966" + significantDigits
            formattedNational = Self.group(significantDigits, lengths: [3, 3, 4])
            formattedInternational = "+966 " + formattedNational
        case .unified:
            nationalDigits = significantDigits
            e164 = "+966" + significantDigits
            formattedNational = Self.group(significantDigits, lengths: [3, 3, 3])
            formattedInternational = "+966 " + formattedNational
        case .shortCode:
            nationalDigits = significantDigits
            e164 = nil
            formattedNational = significantDigits
            formattedInternational = nil
        }
    }

    public static func parse(_ input: String) throws -> SaudiNumber {
        let normalized = try normalize(input)
        guard !normalized.isEmpty else { throw NumberParsingError.empty }

        var digits = normalized
        var isInternational = false

        if digits.hasPrefix("+") {
            let withoutPlus = String(digits.dropFirst())
            guard withoutPlus.hasPrefix("966") else {
                throw NumberParsingError.unsupportedCountry
            }
            digits = String(withoutPlus.dropFirst(3))
            isInternational = true
        } else if digits.hasPrefix("00") {
            let withoutExitCode = String(digits.dropFirst(2))
            guard withoutExitCode.hasPrefix("966") else {
                throw NumberParsingError.unsupportedCountry
            }
            digits = String(withoutExitCode.dropFirst(3))
            isInternational = true
        } else if digits.hasPrefix("966") {
            digits = String(digits.dropFirst(3))
            isInternational = true
        }

        guard !digits.isEmpty else { throw NumberParsingError.invalidLength }

        if isInternational {
            guard !digits.hasPrefix("0") else {
                // Never quietly repair +966 (0) 5... into a different input.
                throw NumberParsingError.internationalTrunkPrefix
            }
            guard !supportedShortCodes.contains(digits) else {
                throw NumberParsingError.invalidLength
            }
        } else {
            if supportedShortCodes.contains(digits) {
                return SaudiNumber(significantDigits: digits, kind: .shortCode)
            }
            if digits.hasPrefix("0") {
                digits = String(digits.dropFirst())
                // A domestic trunk belongs only to geographic/mobile numbers.
                guard digits.hasPrefix("1") || digits.hasPrefix("5") else {
                    throw NumberParsingError.invalidPrefix
                }
            }
        }

        if digits.hasPrefix("5") {
            guard digits.count == 9 else { throw NumberParsingError.invalidLength }
            return SaudiNumber(significantDigits: digits, kind: .mobile)
        }
        if digits.hasPrefix("1") {
            guard digits.count == 9 else { throw NumberParsingError.invalidLength }
            guard geographicPrefixes.contains(String(digits.prefix(2))) else {
                throw NumberParsingError.invalidPrefix
            }
            return SaudiNumber(significantDigits: digits, kind: .fixedLine)
        }
        if digits.hasPrefix("800") {
            guard digits.count == 10 else { throw NumberParsingError.invalidLength }
            return SaudiNumber(significantDigits: digits, kind: .tollFree)
        }
        if digits.hasPrefix("920") {
            guard digits.count == 9 else { throw NumberParsingError.invalidLength }
            return SaudiNumber(significantDigits: digits, kind: .unified)
        }
        throw NumberParsingError.invalidPrefix
    }

    private static func normalize(_ input: String) throws -> String {
        // Bound work before allocation. Count scalars, not grapheme clusters:
        // a single grapheme can contain many combining marks.
        guard input.unicodeScalars.count <= 128 else { throw NumberParsingError.invalidLength }
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        var output = ""
        output.reserveCapacity(trimmed.utf8.count)
        var parenthesisDepth = 0

        for scalar in trimmed.unicodeScalars {
            let value = scalar.value
            if (0x30...0x39).contains(value) {
                output.unicodeScalars.append(scalar)
            } else if (0x660...0x669).contains(value) {
                output.unicodeScalars.append(UnicodeScalar(0x30 + value - 0x660)!)
            } else if (0x6F0...0x6F9).contains(value) {
                output.unicodeScalars.append(UnicodeScalar(0x30 + value - 0x6F0)!)
            } else {
                switch value {
                case 0x2B: // ASCII +, only at the beginning of a single number.
                    guard output.isEmpty else { throw NumberParsingError.ambiguousInput }
                    output.append("+")
                case 0x28:
                    guard parenthesisDepth == 0 else { throw NumberParsingError.ambiguousInput }
                    parenthesisDepth = 1
                case 0x29:
                    guard parenthesisDepth == 1 else { throw NumberParsingError.ambiguousInput }
                    parenthesisDepth = 0
                case 0x20, 0x09, 0x00A0, 0x2009, 0x202F,
                     0x2D, 0x2010, 0x2011, 0x2012, 0x2013:
                    // Horizontal spaces and common typographic number separators.
                    continue
                case 0x061C, 0x200E, 0x200F, 0x2066, 0x2067, 0x2068, 0x2069:
                    // Direction marks/isolates that legitimately surround RTL text.
                    // Embeddings and overrides (e.g. U+202E) are NOT stripped.
                    continue
                case 0x0A, 0x0D, 0x2028, 0x2029, 0x2C, 0x3B, 0x2F, 0x5C, 0x7C, 0x23, 0x2A:
                    // No lists, dial modifiers, extension separators or USSD.
                    throw NumberParsingError.ambiguousInput
                default:
                    throw NumberParsingError.unsupportedCharacters
                }
            }
        }
        guard parenthesisDepth == 0 else { throw NumberParsingError.ambiguousInput }
        return output
    }

    private static func group(_ digits: String, lengths: [Int]) -> String {
        var cursor = digits.startIndex
        return lengths.map { length in
            let end = digits.index(cursor, offsetBy: length)
            defer { cursor = end }
            return String(digits[cursor..<end])
        }.joined(separator: " ")
    }
}
