import XCTest
@testable import RinwaaCore

final class SaudiNumberTests: XCTestCase {
    // Numeric fixtures test syntax only. None denotes a claimed identity,
    // verified subscriber, allocated number, live service, or callable demo.

    func testNationalMobileHasUnambiguousRepresentations() throws {
        let number = try SaudiNumber.parse("0501234567")
        XCTAssertEqual(number.kind, .mobile)
        XCTAssertEqual(number.nationalDigits, "0501234567")
        XCTAssertEqual(number.e164, "+966501234567")
        XCTAssertEqual(number.formattedNational, "050 123 4567")
        XCTAssertEqual(number.formattedInternational, "+966 50 123 4567")
    }

    func testEquivalentMobileInputForms() throws {
        let expected = try SaudiNumber.parse("0501234567")
        for input in ["501234567", "+966501234567", "00966501234567", "966501234567",
                      "+966 (50) 123-4567", "  050 123 4567  ", "\n0501234567\n"] {
            XCTAssertEqual(try SaudiNumber.parse(input), expected, input)
        }
    }

    func testArabicIndicDigitsNormalizeWithoutChangingTheNumber() throws {
        let number = try SaudiNumber.parse("٠٥٠ ١٢٣ ٤٥٦٧")
        XCTAssertEqual(number.e164, "+966501234567")
        XCTAssertEqual(try SaudiNumber.parse("+٩٦٦ ٥٠ ١٢٣ ٤٥٦٧"), number)
    }

    func testPersianDigitsNormalizeWithoutChangingTheNumber() throws {
        XCTAssertEqual(try SaudiNumber.parse("۰۰۹۶۶۵۰۱۲۳۴۵۶۷").e164, "+966501234567")
    }

    func testMixedSupportedDigitScriptsRemainTheSameDigits() throws {
        XCTAssertEqual(try SaudiNumber.parse("0٥۰12٣۴5٦۷").nationalDigits, "0501234567")
    }

    func testHarmlessRTLMarksAndCommonSpacesAreAccepted() throws {
        let input = "\u{061C}\u{2066}+966\u{00A0}50\u{202F}123\u{2009}4567\u{2069}\u{200F}"
        XCTAssertEqual(try SaudiNumber.parse(input).e164, "+966501234567")
    }

    func testEachOfficialGeographicPrefix() throws {
        for prefix in ["011", "012", "013", "014", "016", "017"] {
            let number = try SaudiNumber.parse(prefix + "2345678")
            XCTAssertEqual(number.kind, .fixedLine)
            XCTAssertEqual(number.formattedNational, prefix + " 234 5678")
            XCTAssertEqual(number.e164, "+966" + String(prefix.dropFirst()) + "2345678")
            XCTAssertEqual(try SaudiNumber.parse(String(prefix.dropFirst()) + "2345678"), number)
        }
    }

    func testUnsupportedGeographicPrefixesAreNotGuessed() {
        for input in ["0102345678", "0152345678", "0182345678", "0192345678"] {
            assertParseError(input, .invalidPrefix)
        }
    }

    func testTollFreeUsesTenDigitNSNWithoutDomesticTrunk() throws {
        let number = try SaudiNumber.parse("8001234567")
        XCTAssertEqual(number.kind, .tollFree)
        XCTAssertEqual(number.nationalDigits.count, 10)
        XCTAssertEqual(number.e164, "+9668001234567")
        XCTAssertEqual(number.formattedNational, "800 123 4567")
        XCTAssertEqual(try SaudiNumber.parse("009668001234567"), number)
        assertParseError("08001234567", .invalidPrefix)
        assertParseError("800123456", .invalidLength)
    }

    func testUnified920RangeIncludes9200Through9209() throws {
        for fourthDigit in 0...9 {
            let digits = "920\(fourthDigit)12345"
            let number = try SaudiNumber.parse(digits)
            XCTAssertEqual(number.kind, .unified)
            XCTAssertEqual(number.e164, "+966" + digits)
            XCTAssertEqual(number.nationalDigits.count, 9)
        }
        assertParseError("92012345", .invalidLength)
        assertParseError("9200123456", .invalidLength)
        assertParseError("0920123456", .invalidPrefix)
    }

    func testSupportedShortCodesAreAlwaysNationalOnly() throws {
        for code in SaudiNumber.supportedShortCodes {
            let number = try SaudiNumber.parse(code)
            XCTAssertEqual(number.kind, .shortCode)
            XCTAssertEqual(number.nationalDigits, code)
            XCTAssertNil(number.e164)
            XCTAssertNil(number.formattedInternational)
            XCTAssertEqual(number.formattedNational, code)
        }
    }

    func testShortCodesCannotBecomeInternationalCallerIDs() {
        for code in SaudiNumber.supportedShortCodes {
            for prefix in ["+966", "00966", "966"] {
                assertParseError(prefix + code, .invalidLength)
            }
        }
    }

    func testUnknownShortCodeIsNotLabeledAsAService() {
        // 123 starts like a geographic number but is too short. Its important
        // contract is rejection, never acceptance as a national service code.
        assertParseError("123", .invalidLength)
        for input in ["900", "912", "991", "9999"] {
            assertParseError(input, .invalidPrefix)
        }
    }

    func testInternationalTrunkMistakeRequiresCorrection() {
        for input in ["+9660501234567", "009660112345678", "96608001234567", "+966 (0) 50 123 4567"] {
            assertParseError(input, .internationalTrunkPrefix)
        }
    }

    func testForeignCountryIsExplicitlyUnsupported() {
        for input in ["+971501234567", "00971501234567", "+12025550123", "00442079460000"] {
            assertParseError(input, .unsupportedCountry)
        }
    }

    func testNoSilentTruncationOrPadding() {
        for input in ["050123456", "05012345678", "+96650123456", "+9665012345678",
                      "011234567", "01123456789", "80012345678", "9201234567"] {
            assertParseError(input, .invalidLength)
        }
    }

    func testFullWidthAndUnrelatedNumeralScriptsAreRejected() {
        for input in ["０５０１２３４５６７", "०५०१२३४५६७", "＋966501234567"] {
            assertParseError(input, .unsupportedCharacters)
        }
    }

    func testWordsExtensionsAndPhoneURIsAreNotSilentlyStripped() {
        for input in ["tel:+966501234567", "0501234567 ext 4", "0501234567x4", "abc0501234567", "050.123.4567"] {
            assertParseError(input, .unsupportedCharacters)
        }
    }

    func testListsAndDialModifiersAreRejected() {
        for input in ["0501234567\n0551234567", "0501234567,0551234567", "0501234567/0551234567",
                      "+966501234567;+966551234567", "0501234567#", "*123#",
                      "0501234567|0551234567", "0501234567\u{2028}0551234567"] {
            assertParseError(input, .ambiguousInput)
        }
    }

    func testMultiplePlusSignsAndMidNumberPlusAreRejected() {
        for input in ["++966501234567", "+966+501234567", "050+1234567"] {
            assertParseError(input, .ambiguousInput)
        }
    }

    func testUnbalancedAndNestedParenthesesAreRejected() {
        for input in ["(0501234567", "0501234567)", "((050))1234567"] {
            assertParseError(input, .ambiguousInput)
        }
    }

    func testDangerousInvisibleCharactersAreNotSilentlyRemoved() {
        for invisible in ["\u{202E}", "\u{202D}", "\u{202A}", "\u{200B}", "\u{200D}", "\u{FEFF}"] {
            assertParseError("050" + invisible + "1234567", .unsupportedCharacters)
        }
    }

    func testEmptyAndFormattingOnlyInputsStayEmpty() {
        for input in ["", " \t\n", "- ()", "\u{200F}\u{061C}"] {
            assertParseError(input, .empty)
        }
    }

    func testInputBoundIsMeasuredBeforeNormalization() {
        assertParseError(String(repeating: " ", count: 129), .invalidLength)
        assertParseError("0501234567" + String(repeating: "\u{200F}", count: 119), .invalidLength)
        assertParseError(String(repeating: "1", count: 5000), .invalidLength)
    }

    func testEveryLongNumberRepresentationRoundTrips() throws {
        let fixtures = ["0501234567", "0571234567", "0112345678", "0172345678", "8001234567", "920012345", "920912345"]
        for fixture in fixtures {
            let number = try SaudiNumber.parse(fixture)
            let e164 = try XCTUnwrap(number.e164)
            let international = try XCTUnwrap(number.formattedInternational)
            XCTAssertEqual(try SaudiNumber.parse(e164), number)
            XCTAssertEqual(try SaudiNumber.parse(international), number)
            XCTAssertEqual(try SaudiNumber.parse(number.formattedNational), number)
            XCTAssertTrue(e164.hasPrefix("+966"))
            XCTAssertLessThanOrEqual(e164.dropFirst().count, 15)
            XCTAssertTrue(e164.dropFirst().allSatisfy { ("0"..."9").contains(String($0)) })
        }
    }

    func testMobileShapesDoNotEncodeCarrierOrAllocationAssumptions() throws {
        // Includes reserved or special-use shapes. The result is a shape only;
        // UI must not present it as verification of an allocated mobile service.
        for secondDigit in 0...9 {
            XCTAssertEqual(try SaudiNumber.parse("05\(secondDigit)1234567").kind, .mobile)
        }
    }

    func testMaskedDemoTokensCannotBeUsedAsRealNumbers() {
        for input in ["05X XXX XXXX", "DEMO-001", "+966 5X XXX XXXX"] {
            assertParseError(input, .unsupportedCharacters)
        }
    }

    func testBoundedMobileFormattingPreservesEveryGeneratedDigit() throws {
        var generator = FixtureGenerator(seed: 0x52494E57414101)
        for _ in 0..<128 {
            let significant = "5" + padded(generator.next() % 100_000_000, width: 8)
            try assertRepresentationInvariants(national: "0" + significant,
                                               international: "+966" + significant,
                                               kind: .mobile)
        }
    }

    func testBoundedGeographicFormattingPreservesEveryGeneratedDigit() throws {
        var generator = FixtureGenerator(seed: 0x52494E57414102)
        let prefixes = ["11", "12", "13", "14", "16", "17"]
        for index in 0..<128 {
            let significant = prefixes[index % prefixes.count] + padded(generator.next() % 10_000_000, width: 7)
            try assertRepresentationInvariants(national: "0" + significant,
                                               international: "+966" + significant,
                                               kind: .fixedLine)
        }
    }

    func testBoundedFreephoneFormattingPreservesEveryGeneratedDigit() throws {
        var generator = FixtureGenerator(seed: 0x52494E57414103)
        for _ in 0..<128 {
            let digits = "800" + padded(generator.next() % 10_000_000, width: 7)
            try assertRepresentationInvariants(national: digits,
                                               international: "+966" + digits,
                                               kind: .tollFree)
        }
    }

    func testBoundedUnifiedFormattingPreservesEveryGeneratedDigit() throws {
        var generator = FixtureGenerator(seed: 0x52494E57414104)
        for _ in 0..<128 {
            let digits = "920" + padded(generator.next() % 1_000_000, width: 6)
            try assertRepresentationInvariants(national: digits,
                                               international: "+966" + digits,
                                               kind: .unified)
        }
    }

    private func assertRepresentationInvariants(
        national: String,
        international: String,
        kind: SaudiNumberKind,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let number = try SaudiNumber.parse(national)
        XCTAssertEqual(number.kind, kind, file: file, line: line)
        XCTAssertEqual(number.nationalDigits, national, file: file, line: line)
        XCTAssertEqual(number.e164, international, file: file, line: line)
        let representations = [
            national,
            international,
            "00" + String(international.dropFirst()),
            String(international.dropFirst()),
            number.formattedNational,
            try XCTUnwrap(number.formattedInternational, file: file, line: line),
            translateDigits(national, alphabet: Array("٠١٢٣٤٥٦٧٨٩")),
            translateDigits(international, alphabet: Array("۰۱۲۳۴۵۶۷۸۹"))
        ]
        for representation in representations {
            XCTAssertEqual(try SaudiNumber.parse(representation), number, file: file, line: line)
        }

        // A formatter must not make two different numbers collapse by silently
        // deleting or adding a significant digit. Test both boundary mutations
        // against each generated shape and both national/international inputs.
        for representation in [national, international] {
            XCTAssertThrowsError(try SaudiNumber.parse(representation + "7"), file: file, line: line)
            XCTAssertThrowsError(try SaudiNumber.parse(String(representation.dropLast())), file: file, line: line)
        }
    }

    private func translateDigits(_ input: String, alphabet: [Character]) -> String {
        String(input.map { character in
            guard let value = character.wholeNumberValue else { return character }
            return alphabet[value]
        })
    }

    private func padded(_ value: UInt64, width: Int) -> String {
        let digits = String(value)
        return String(repeating: "0", count: width - digits.count) + digits
    }

    private struct FixtureGenerator {
        var state: UInt64
        init(seed: UInt64) { state = seed }
        mutating func next() -> UInt64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return state
        }
    }

    private func assertParseError(
        _ input: String,
        _ expected: NumberParsingError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(try SaudiNumber.parse(input), input, file: file, line: line) { error in
            XCTAssertEqual(error as? NumberParsingError, expected, input, file: file, line: line)
        }
    }
}
