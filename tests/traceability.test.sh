#!/usr/bin/env bash
# Tests the traceability script of the living-documentation skill. Usage: bash tests/traceability.test.sh

set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0
DOCS="$WORK/src/docs/asciidoc"
TESTS="$WORK/src/test/java/com/acme"

mkdir -p "$(dirname "$DOCS")" "$TESTS" "$WORK/src/test/webapp"
cp -R "$ROOT/skills/living-documentation/assets/asciidoc" "$DOCS"

run() {
  OUTPUT=$(node "$ROOT/skills/living-documentation/assets/traceability.mjs" "$WORK" 2>&1)
  CODE=$?
}

report() {
  if [ "$2" -eq 0 ]; then echo "ok   $1"; else echo "FAIL $1"; echo "$OUTPUT"; failures=$((failures + 1)); fi
}

run
report "sample documents are accepted" "$CODE"

printf '// status: active\n// audience: client\n== RG-002: At most three loans per member\n' > "$DOCS/_rules/RG-002.adoc"
run
[ "$CODE" -eq 1 ] && [[ "$OUTPUT" == *"RG-002: active rule without test"* ]]
report "active rule without test is refused" $?

cat > "$TESTS/LoansTest.java" <<'JAVA'
@UnitTest
class LoansTest {

  @Test
  @Tag("RG-002")
  void shouldNotBorrowMoreThanThreeBooks() {}
}
JAVA
printf "it('RG-002 hides the borrow button', () => {});\n" > "$WORK/src/test/webapp/Loans.spec.ts"
run
report "tested rule is accepted" "$CODE"
grep -q 'LoansTest.java: shouldNotBorrowMoreThanThreeBooks' "$DOCS/_generated/team-matrix.adoc" &&
  grep -q 'Loans.spec.ts: RG-002 hides the borrow button' "$DOCS/_generated/team-matrix.adoc"
report "team matrix names the tests" $?

! grep -q 'RG-001' "$DOCS/_generated/client-rules.adoc" && grep -q 'RG-002' "$DOCS/_generated/client-rules.adoc"
report "client document only holds client rules" $?
! grep -q 'LoansTest' "$DOCS/_generated/client-matrix.adoc"
report "client matrix hides test names" $?

printf 'class OtherTest {\n  @Tag("RG-404")\n  void shouldFail() {}\n}\n' > "$TESTS/OtherTest.java"
run
[ "$CODE" -eq 1 ] && [[ "$OUTPUT" == *"RG-404: named in"* ]]
report "unknown rule is refused" $?

mkdir -p "$WORK/migration/rules"
touch "$WORK/migration/rules/RG-404.adoc"
run
report "rule of a slice being migrated is accepted" "$CODE"

[ "$failures" -eq 0 ] || { echo "$failures failure(s)"; exit 1; }
