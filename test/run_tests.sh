#!/usr/bin/env bash
set -u; export LC_ALL=C; cd "$(dirname "$0")/.." || exit 1
T=./csvpeek; fail=0; count=0
pass(){ count=$((count+1)); echo "PASS $1"; }
bad(){ count=$((count+1)); echo "FAIL $1"; fail=1; }
has(){ if printf '%s\n' "$2" | grep -qF "$3"; then pass "$1"; else bad "$1"; fi; }
got=$("$T" test/fixtures/people.csv)
[ "$got" = "$(cat test/expected-people.txt)" ] && pass "exact people report" || { bad "exact people report"; diff test/expected-people.txt <(printf '%s\n' "$got") | head -20; }
[ "$("$T" < test/fixtures/people.csv)" = "$got" ] && pass "stdin matches file" || bad "stdin matches file"
m=$("$T" test/fixtures/multiline.csv)
has "quoted newline rows" "$m" "rows: 2"
has "quoted newline escaped" "$m" 'line one\nline two'
has "crlf no ragged" "$m" "ragged_rows: 0"
has "sample 1" "$("$T" --sample 1 test/fixtures/people.csv)" "  1: Ada"
if "$T" --sample 1 test/fixtures/people.csv | grep -q "  2:"; then bad "sample limit"; else pass "sample limit"; fi
e=$("$T" < /dev/null); has "empty rows" "$e" "rows: 0"; has "empty header" "$e" "header: (none)"
has "header only" "$(printf 'a,b\n' | "$T")" "columns: 2"
has "extra fields ragged" "$(printf 'a,b\n1,2,3\n' | "$T")" "ragged_rows: 1"
has "quoted empty is data" "$(printf 'a\n""\n' | "$T")" "rows: 1"
"$T" /no/such/file 2>/dev/null; [ $? -ne 0 ] && pass "missing file exits nonzero" || bad "missing file exits nonzero"
"$T" --sample x 2>/dev/null; [ $? -eq 2 ] && pass "bad sample exits 2" || bad "bad sample exits 2"
out=$(printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' '{"jsonrpc":"2.0","method":"notifications/initialized"}' '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"csv_peek","arguments":{"text":"a,b\n1,\n"}}}' | "$T" mcp)
has "mcp initialize" "$out" '"name":"csvpeek"'
has "mcp tools/list" "$out" '"name":"csv_peek"'
has "mcp tools/call" "$out" 'rows: 1'
has "mcp empty count" "$out" 'b: 1'
echo "$count checks"
[ "$fail" = 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"; exit "$fail"
