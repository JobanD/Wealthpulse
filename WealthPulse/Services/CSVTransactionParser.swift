import Foundation

struct ParsedTransaction {
    let date: Date
    let description: String
    let rawDescription: String
    let amount: Double
}

enum CSVParserError: Error, LocalizedError {
    case invalidEncoding
    case invalidRow(String)

    var errorDescription: String? {
        switch self {
        case .invalidEncoding:
            return "Unable to read CSV text as UTF-8."
        case .invalidRow(let row):
            return "Invalid CSV row: \(row)"
        }
    }
}

struct CSVTransactionParser {
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_CA")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    func parse(csvText: String) throws -> [ParsedTransaction] {
        let lines = csvText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !lines.isEmpty else { return [] }

        // Assumes one bank format:
        // Date, Description, Amount
        let dataLines: [String]
        if lines[0].lowercased().contains("date") {
            dataLines = Array(lines.dropFirst())
        } else {
            dataLines = lines
        }

        return try dataLines.map(parseLine)
    }

    func parse(data: Data) throws -> [ParsedTransaction] {
        guard let csvText = String(data: data, encoding: .utf8) else {
            throw CSVParserError.invalidEncoding
        }
        return try parse(csvText: csvText)
    }

    private func parseLine(_ line: String) throws -> ParsedTransaction {
        let columns = splitCSVColumns(line)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }

        guard columns.count == 3 else {
            throw CSVParserError.invalidRow(line)
        }

        guard let date = dateFormatter.date(from: columns[0]) else {
            throw CSVParserError.invalidRow(line)
        }

        let rawDescription = columns[1]
        let cleanedAmount = columns[2]
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")

        guard let amount = Double(cleanedAmount) else {
            throw CSVParserError.invalidRow(line)
        }

        return ParsedTransaction(
            date: date,
            description: rawDescription,
            rawDescription: rawDescription,
            amount: amount
        )
    }

    private func splitCSVColumns(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false

        for char in line {
            if char == "\"" {
                inQuotes.toggle()
                continue
            }

            if char == "," && !inQuotes {
                result.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }

        result.append(current)
        return result
    }
}
