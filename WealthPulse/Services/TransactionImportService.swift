import Foundation
import SwiftData
import CryptoKit

struct TransactionImportResult {
    let importedCount: Int
    let skippedAsDuplicate: Bool
}

struct TransactionImportService {
    private let parser = CSVTransactionParser()

    @discardableResult
    func importCSVData(
        _ data: Data,
        fileName: String,
        modelContext: ModelContext
    ) throws -> TransactionImportResult {
        let hash = sha256Hex(data)

        let batchDescriptor = FetchDescriptor<ImportBatch>(
            predicate: #Predicate { $0.fileHash == hash }
        )
        if let _ = try modelContext.fetch(batchDescriptor).first {
            return TransactionImportResult(importedCount: 0, skippedAsDuplicate: true)
        }

        let parsed = try parser.parse(data: data)
        guard !parsed.isEmpty else {
            return TransactionImportResult(importedCount: 0, skippedAsDuplicate: false)
        }

        let account = try existingOrDefaultAccount(modelContext: modelContext)
        let batch = ImportBatch(fileName: fileName, fileHash: hash)
        modelContext.insert(batch)

        for item in parsed {
            let transaction = Transaction(
                date: item.date,
                description: item.description,
                rawDescription: item.rawDescription,
                amount: item.amount,
                account: account,
                importBatch: batch
            )
            modelContext.insert(transaction)
        }

        try modelContext.save()
        return TransactionImportResult(importedCount: parsed.count, skippedAsDuplicate: false)
    }

    private func existingOrDefaultAccount(modelContext: ModelContext) throws -> Account {
        if let existing = try modelContext.fetch(FetchDescriptor<Account>()).first {
            return existing
        }

        let account = Account(name: "Primary Account", institution: "Manual CSV Import")
        modelContext.insert(account)
        return account
    }

    private func sha256Hex(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
