import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Transaction.date, order: .reverse)])
    private var transactions: [Transaction]

    @State private var showingImporter = false
    @State private var activeAlert: AlertState?

    private let importService = TransactionImportService()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Button("Import CSV") {
                    showingImporter = true
                }
                .buttonStyle(.borderedProminent)
                .padding()

                List {
                    if transactions.isEmpty {
                        ContentUnavailableView(
                            "No Transactions",
                            systemImage: "tray",
                            description: Text("Import a CSV file to get started.")
                        )
                    } else {
                        ForEach(transactions) { transaction in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(transaction.date, format: Date.FormatStyle(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                Text(transaction.description)
                                    .font(.body)

                                Text(transaction.amount, format: .currency(code: "CAD"))
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("WealthPulse")
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [UTType.commaSeparatedText, UTType.plainText],
                allowsMultipleSelection: false
            ) { result in
                handleImportResult(result)
            }
            .alert(item: $activeAlert) { alert in
                Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }

    private func handleImportResult(_ result: Result<[URL], Error>) {
        do {
            let urls = try result.get()
            guard let url = urls.first else { return }
            try importTransactions(from: url)
        } catch {
            activeAlert = AlertState(title: "Import Failed", message: error.localizedDescription)
        }
    }

    private func importTransactions(from url: URL) throws {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        let data = try Data(contentsOf: url)
        let result = try importService.importCSVData(
            data,
            fileName: url.lastPathComponent,
            modelContext: modelContext
        )

        if result.skippedAsDuplicate {
            activeAlert = AlertState(
                title: "Import Skipped",
                message: "This file was already imported and was skipped."
            )
        } else {
            activeAlert = AlertState(
                title: "Import Complete",
                message: "Imported \(result.importedCount) transaction(s)."
            )
        }
    }
}

private struct AlertState: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

#Preview {
    ContentView()
        .modelContainer(for: [Account.self, Transaction.self, ImportBatch.self], inMemory: true)
}
