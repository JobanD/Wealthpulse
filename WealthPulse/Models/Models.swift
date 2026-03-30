import Foundation
import SwiftData

@Model
final class Account {
    @Attribute(.unique) var id: UUID
    var name: String
    var institution: String

    init(
        id: UUID = UUID(),
        name: String,
        institution: String
    ) {
        self.id = id
        self.name = name
        self.institution = institution
    }
}

@Model
final class ImportBatch {
    @Attribute(.unique) var id: UUID
    var fileName: String
    var importedAt: Date
    var fileHash: String

    init(
        id: UUID = UUID(),
        fileName: String,
        importedAt: Date = Date(),
        fileHash: String = ""
    ) {
        self.id = id
        self.fileName = fileName
        self.importedAt = importedAt
        self.fileHash = fileHash
    }
}

@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var date: Date
    var `description`: String
    var rawDescription: String
    var amount: Double

    var account: Account?
    var importBatch: ImportBatch?

    init(
        id: UUID = UUID(),
        date: Date,
        description: String,
        rawDescription: String,
        amount: Double,
        account: Account? = nil,
        importBatch: ImportBatch? = nil
    ) {
        self.id = id
        self.date = date
        self.`description` = description
        self.rawDescription = rawDescription
        self.amount = amount
        self.account = account
        self.importBatch = importBatch
    }
}
