#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_PATH="/tmp/wealthpulse_parser_smoke_test"

swiftc \
  "$ROOT_DIR/WealthPulse/Services/CSVTransactionParser.swift" \
  "$ROOT_DIR/Scripts/parser_smoke_test.swift" \
  -o "$BIN_PATH"

"$BIN_PATH"
