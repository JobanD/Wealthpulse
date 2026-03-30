import Foundation

@main
struct ParserSmokeTest {
    static func main() {
        do {
            try testSampleFileImport()
            try testQuotedCSVImport()
            print("PASS: parser smoke tests")
        } catch {
            fputs("FAIL: \(error)\n", stderr)
            exit(1)
        }
    }

    private static func testSampleFileImport() throws {
        let parser = CSVTransactionParser()
        let fileURL = URL(fileURLWithPath: "Samples/sample-transactions.csv")
        let data = try Data(contentsOf: fileURL)
        let rows = try parser.parse(data: data)

        guard rows.count == 3 else {
            throw TestError("Expected 3 rows from sample file, got \(rows.count)")
        }

        guard rows.first?.description == "Coffee Shop" else {
            throw TestError("Expected first description to be Coffee Shop")
        }

        guard rows.first?.amount == -5.45 else {
            throw TestError("Expected first amount to be -5.45")
        }
    }

    private static func testQuotedCSVImport() throws {
        let parser = CSVTransactionParser()
        let csv = """
        Date,Description,Amount
        2026-03-04,"Dining, Downtown",-42.10
        2026-03-05,Rent,"1,850.00"
        """

        let rows = try parser.parse(csvText: csv)

        guard rows.count == 2 else {
            throw TestError("Expected 2 rows from quoted CSV, got \(rows.count)")
        }

        guard rows[0].description == "Dining, Downtown" else {
            throw TestError("Expected comma-containing description to parse")
        }

        guard rows[1].amount == 1850.00 else {
            throw TestError("Expected thousands-formatted amount to parse")
        }
    }
}

private struct TestError: Error, CustomStringConvertible {
    let message: String

    init(_ message: String) {
        self.message = message
    }

    var description: String { message }
}
