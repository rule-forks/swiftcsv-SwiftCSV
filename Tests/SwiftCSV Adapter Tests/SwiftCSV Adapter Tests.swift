import Testing

@testable import SwiftCSV

@Suite struct `SwiftCSV Adapter Tests` {
    struct Outcome: Equatable {
        var rows: [[String]] = []
        var failure: String?
    }

    static func outcome(_ body: (@escaping ([String]) -> Void) throws -> Void) -> Outcome {
        var outcome = Outcome()
        do { try body { outcome.rows.append($0) } } catch { outcome.failure = "\(error)" }
        return outcome
    }

    static func adapted(_ text: String, _ delimiter: CSVDelimiter, _ offset: Int, _ limit: Int?) -> Outcome {
        outcome {
            try Parser.enumerateAsArray(text: text, delimiter: delimiter, startAt: offset, rowLimit: limit, rowCallback: $0)
        }
    }

    static func original(_ text: String, _ delimiter: CSVDelimiter, _ offset: Int, _ limit: Int?) -> Outcome {
        outcome {
            try Parser.enumerateRest(
                Parser.Rest(index: text.startIndex, row: 0), text: text, delimiter: delimiter, startAt: offset,
                maxRowIndex: limit.flatMap { $0 < 0 ? nil : offset + $0 }, rowCallback: $0)
        }
    }

    struct Generator: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return state ^ (state >> 29)
        }
    }

    static let pieces = [
        "a", "b", "é", "🐠", ",", ",", ",", ";", "\t", "\"", "\"", "\"", "\"\"", "\n", "\n", "\r", "\r\n", " ",
        "\u{301}", "\u{600}", "\u{200D}", "\u{A0}", "\u{2028}", "\u{37E}", "\u{0}", "\u{FEFF}", "\"x\"", ",\"y\",",
    ]

    static let delimiters: [CSVDelimiter] = [.comma, .semicolon, .tab, " ", "x", "🐠", "\"", "\n"]

    @Test(arguments: 0..<8) func `both ways of reading give the same rows and the same error`(seed: UInt64) {
        var generator = Generator(state: seed)
        for _ in 0..<5_000 {
            let count = Int.random(in: 0..<14, using: &generator)
            let text = (0..<count).map { _ in Self.pieces.randomElement(using: &generator) ?? "" }.joined()
            let delimiter = Self.delimiters.randomElement(using: &generator) ?? .comma
            let offset = Int.random(in: 0..<3, using: &generator)
            let limit = [nil, nil, -1, 0, 1, 2].randomElement(using: &generator) ?? nil
            #expect(
                Self.adapted(text, delimiter, offset, limit) == Self.original(text, delimiter, offset, limit),
                "\(text.debugDescription) \(delimiter) \(offset) \(String(describing: limit))")
        }
    }

    @Test(arguments: ["a,b\n1,2\n", "\"a, b\",c\r\n1,\"é\"\"\"\r\n\r\n", "é,ü\n名,前", "a\tb", "a,", "a,\"\""])
    func `ordinary text is read by the reader of RFC 4180 alone`(text: String) {
        let rest = Parser.enumerateRecords(text: text, delimiter: .comma, startAt: 0, maxRowIndex: nil) { _ in }
        #expect(rest == nil)
    }

    @Test(arguments: ["a\n x", "a\n\"b\" ,c", "a\nb\"\"c", "a\nb\"", "a\n\"b"])
    func `the original's own reading starts at the first record that needs it`(text: String) {
        let rest = Parser.enumerateRecords(text: text, delimiter: .comma, startAt: 0, maxRowIndex: nil) { _ in }
        #expect(rest?.row == 1)
        #expect(rest.map { text[..<$0.index] } == "a\n")
    }
}
