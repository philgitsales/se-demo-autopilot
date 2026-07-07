#!/usr/bin/env bash
# lint-guides.sh — enforce the "no org-state in durable guides" contract.
#
# Scans guides/ (and optionally reference/) for org-state leaks:
#   - concrete org aliases (deny-list, NOT a broad *_sdo pattern — that
#     false-positives on documented placeholders like my_sdo / new_sdo)
#   - Salesforce instance hosts (storm-<hex>)
#   - concrete record IDs (18/15-char, common Data Cloud / MC prefixes)
#   - completion markers (✅ / "FULLY WORKING in <org>") on HEADER lines only
#
# Placeholders are ALLOWED and must never trip the lint:
#   <org> <instance> <rulesetId> <MID> <dataspaceName> my_sdo new_sdo YOUR_ALIAS $ORG
#
# Usage:  scripts/lint-guides.sh [dir ...]   (default: guides)
# Exit:   0 = clean, 1 = leak found.

set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

DIRS=("${@:-guides}")

# --- Deny-list: concrete org aliases that have ever been real in this project.
# Add new real aliases here as orgs are created; NEVER add placeholders.
ALIAS_DENY='phil_master_sdo|qbrix_sdo'

# --- Instance hosts (storm-<hex>.my.salesforce...). Placeholders use <instance>.
INSTANCE='storm-[0-9a-f]{6,}'

# --- Concrete record IDs: 15- or 18-char SF IDs with Data-Cloud / MC prefixes
#     we actually use. Kept specific to avoid matching prose words.
#     00D=Org, 0vh=DataSpace, 1ir=IR ruleset, 1WM=MktDataConnection,
#     9cg=connection, 7M4=DataConConfig, 3kh=activation BU, 0wS=dataspace map,
#     0g7=data graph, 0PS=PermissionSet, 0Xl=CommSubscription.
RECORD_ID='(00D|0vh|1ir|1WM|9cg|7M4|3kh|0wS|0g7|0PS|0Xl)[A-Za-z0-9]{12,15}'

# --- Inline literal -o/-u/--target-org <real-alias>
INLINE_ORG="(-o|-u|--target-org|--orgs) +($ALIAS_DENY)"

status=0

scan() {
  local label="$1" pattern="$2" grepflag="$3"
  local hits
  # -E extended regex; -n line numbers; -I skip binary; -r recursive.
  hits=$(grep -${grepflag}rEnI "$pattern" "${DIRS[@]}" 2>/dev/null \
         --include='*.md' || true)
  if [[ -n "$hits" ]]; then
    echo "LINT FAIL — $label:"
    echo "$hits" | sed 's/^/  /'
    echo ""
    status=1
  fi
}

scan "concrete org alias" "\b($ALIAS_DENY)\b" ""
scan "instance host" "$INSTANCE" ""
scan "concrete record ID" "$RECORD_ID" ""
scan "inline literal org flag" "$INLINE_ORG" ""

# Completion markers: only flag ✅ / "FULLY WORKING" on HEADER lines (^#...)
# or "Status:" lines — a ✅ inside a "no action needed" table cell is fine.
header_hits=$(grep -rEnI '^\s*#.*(✅|FULLY WORKING)|^\s*\|?\s*Status\s*[:|].*(✅|FULLY WORKING)' \
              "${DIRS[@]}" --include='*.md' 2>/dev/null || true)
if [[ -n "$header_hits" ]]; then
  echo "LINT FAIL — completion marker in a header/status line (belongs in org-state):"
  echo "$header_hits" | sed 's/^/  /'
  echo ""
  status=1
fi

if [[ $status -eq 0 ]]; then
  echo "lint-guides: clean — no org-state leaked into ${DIRS[*]}"
fi
exit $status
