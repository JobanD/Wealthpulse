import XCTest
import SwiftData
@testable import WealthPulse

final class TransactionImportServiceTests: XCTestCase {
    func testImportCreatesTransactionsAndAccount() throws {
        let container = try ModelContainer(
            for: Account.self,
            Transaction.self,
            ImportBatch.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = ModelContext(container)
        let service = TransactionImportService()

        let csv = """
        Date,Description,Amount
        2026-03-01,Coffee Shop,-5.45
        2026-03-02,Payroll,2500.00
        """

        let result = try service.importCSVData(Data(csv.utf8), fileName: "sample.csv", modelContext: context)

        XCTAssertEqual(result.importedCount, 2)
        XCTAssertFalse(result.skippedAsDuplicate)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Transaction>()).count, 2)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Account>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<ImportBatch>()).count, 1)
    }

    func testDuplicateImportIsSkippedUsingFileHash() throws {
        let container = try ModelContainer(
            for: Account.self,
            Transaction.self,
            ImportBatch.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let context = ModelContext(container)
        let service = TransactionImportService()

        let csv = """
        Date,Description,Amount
        2026-03-01,Coffee Shop,-5.45
        """

        _ = try service.importCSVData(Data(csv.utf8), fileName: "sample.csv", modelContext: context)
        let second = try service.importCSVData(Data(csv.utf8), fileName: "sample.csv", modelContext: context)

        XCTAssertTrue(second.skippedAsDuplicate)
        XCTAssertEqual(second.importedCount, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Transaction>()).count, 1)
        XCTAssertEqual(try context.fetch(FetchDescriptor<ImportBatch>()).count, 1)
    }
}
