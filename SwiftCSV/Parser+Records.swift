import ASCII
import Byte
import IETF_RFC_4180

extension Parser {
    struct Rest {
        let index: String.Index
        let row: Int
    }

    static func enumerateRecords(
        text: String,
        delimiter: CSVDelimiter,
        startAt offset: Int,
        maxRowIndex: Int?,
        rowCallback: ([String]) -> Void
    ) -> Rest? {
        let delimiter = Character(delimiter)
        guard let code = delimiter.asciiValue, let separator = IETF.RFC.`4180`.Separator(ASCII.Code(code)) else {
            return Rest(index: text.startIndex, row: 0)
        }
        var reader = IETF.RFC.`4180`.Reader(
            format: IETF.RFC.`4180`.Format(separator: separator, strictness: .lenient)
        )
        let bytes = text.utf8
        var index = bytes.startIndex
        var rest = Rest(index: index, row: 0)
        var previous = ASCII.Code.lf.underlying
        var isAtStart = true
        var isQuoted = false

        while index < bytes.endIndex {
            if let maxRowIndex, rest.row >= maxRowIndex { return nil }
            let byte = bytes[index]
            let next = bytes.index(after: index)
            let isSeparator = !isQuoted && byte == code
            let isQuote = byte == ASCII.Code.quotationMark.underlying

            if isSeparator || isQuote {
                let isAlone = previous < 0x80 && (next == bytes.endIndex || bytes[next] < 0x80)
                guard isAlone || text.holds(Character(Unicode.Scalar(byte)), at: index) else { return rest }
            } else if !isQuoted, byte >= 0xC0 || (isAtStart && byte <= 0x20) {
                let character = text[index]
                let isBlank = isAtStart && character.isWhitespace && !character.isNewline
                guard !isBlank, character != delimiter else { return rest }
            }

            var record: IETF.RFC.`4180`.Record?
            do {
                try reader.read(CollectionOfOne(Byte(bitPattern: byte))) { record = $0 }
            } catch {
                return rest
            }
            if let record {
                if rest.row >= offset { rowCallback(record.fields) }
                rest = Rest(index: next, row: rest.row + 1)
            } else if !isQuoted, byte == ASCII.Code.lf.underlying {
                rest = Rest(index: next, row: rest.row)
            }

            if isQuote { isQuoted.toggle() }
            isAtStart = isSeparator || record != nil || (isAtStart && byte == ASCII.Code.lf.underlying)
            previous = byte
            index = next
        }

        if let maxRowIndex, rest.row >= maxRowIndex { return nil }
        do {
            guard let record = try reader.finish(), rest.row >= offset else { return nil }
            let fields = record.fields.last?.isEmpty == true ? Array(record.fields.dropLast()) : record.fields
            if !fields.isEmpty { rowCallback(fields) }
            return nil
        } catch {
            return rest
        }
    }
}

extension String {
    fileprivate func holds(_ character: Character, at index: String.Index) -> Bool {
        String.Index(index, within: self) != nil && self[index] == character
    }
}
