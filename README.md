# WealthPulse (Week 1 MVP)

Minimal SwiftUI + SwiftData iOS scaffold for importing a CSV and listing transactions.

## Included
- SwiftData models: `Account`, `Transaction`, `ImportBatch`
- Hardcoded parser for CSV format: `Date,Description,Amount`
- SwiftUI `fileImporter` flow for CSV
- Local persistence through SwiftData
- Basic transaction list UI

## Sample CSV
Use `Samples/sample-transactions.csv` to test import.

## Immediate Next Steps
1. Add a repeatable parser smoke test command so CSV import behavior can be validated quickly after changes. ✅ Implemented (`Scripts/run_parser_smoke_test.sh`).
2. Add a tiny in-memory SwiftData import integration test target in Xcode for local macOS validation. ✅ Added starter tests in `WealthPulseTests/TransactionImportServiceTests.swift`.
3. Add a simple duplicate-import guard (hash per file/import batch) to avoid accidental re-imports during MVP testing. ✅ Implemented in `TransactionImportService` using SHA-256 file hash.
