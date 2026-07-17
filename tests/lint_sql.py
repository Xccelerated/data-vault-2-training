#!/usr/bin/env python3
"""Fast, dependency-free static check over every .sql file in tests/sql/.

Doesn't need Docker or a running Postgres - catches the class of mistakes
that would otherwise only surface once you actually run the file: an unclosed
quote, an unbalanced paren, a statement missing its trailing semicolon, or an
empty/placeholder file. It will NOT catch semantic errors (wrong column name,
wrong join) - that's what tests/smoke_test.sh is for.

Usage:
    python3 tests/lint_sql.py [dir]   # defaults to tests/sql
"""
import sys
from pathlib import Path

REQUIRED_KEYWORDS = ("select", "insert", "create", "with")


def strip_line_comments(text: str) -> str:
    out_lines = []
    for line in text.splitlines():
        # naive but fine for our own simple SQL: no "--" appears inside a
        # string literal anywhere in this repo's SQL
        idx = line.find("--")
        out_lines.append(line if idx == -1 else line[:idx])
    return "\n".join(out_lines)


def check_file(path: Path) -> list[str]:
    errors = []
    raw = path.read_text()

    if not raw.strip():
        return [f"{path}: file is empty"]

    stripped = strip_line_comments(raw)

    if not stripped.strip():
        errors.append(f"{path}: file only contains comments")
        return errors

    lowered = stripped.lower()
    if not any(kw in lowered for kw in REQUIRED_KEYWORDS):
        errors.append(f"{path}: no select/insert/create/with found - doesn't look like SQL")

    # single-quoted string literals: total count of ' must be even
    # (postgres escapes an embedded quote as two single quotes, which still
    # nets an even count)
    quote_count = stripped.count("'")
    if quote_count % 2 != 0:
        errors.append(f"{path}: odd number of single quotes ({quote_count}) - an unterminated string literal")

    # paren balance, ignoring anything inside single-quoted strings
    depth = 0
    in_string = False
    for ch in stripped:
        if ch == "'":
            in_string = not in_string
        elif not in_string:
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth < 0:
                    errors.append(f"{path}: unmatched closing ')' found")
                    depth = 0
    if depth != 0:
        errors.append(f"{path}: {depth} unclosed '(' at end of file")

    # every non-blank statement (split on ';', ignoring the trailing empty
    # piece after the last semicolon) should be non-empty
    statements = [s.strip() for s in stripped.split(";")]
    trailing = statements.pop()
    if trailing:
        errors.append(f"{path}: trailing content after the last ';' (or file doesn't end with ';')")
    if not any(statements):
        errors.append(f"{path}: no terminated statements found")
    for i, s in enumerate(statements):
        if s == "":
            errors.append(f"{path}: empty statement (two consecutive ';;' or a leading stray ';') around statement #{i + 1}")

    return errors


def main() -> int:
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "sql"
    files = sorted(target.glob("*.sql"))

    if not files:
        print(f"no .sql files found in {target}")
        return 1

    all_errors = []
    for f in files:
        errs = check_file(f)
        if errs:
            all_errors.extend(errs)
        else:
            print(f"OK    {f}")

    if all_errors:
        print("\nFAILED:")
        for e in all_errors:
            print(f"  - {e}")
        return 1

    print(f"\n{len(files)} file(s) passed static checks.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
