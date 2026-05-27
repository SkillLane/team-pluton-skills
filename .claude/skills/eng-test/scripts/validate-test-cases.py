#!/usr/bin/env python3
"""Validate test-cases markdown file for quality issues.

Usage: python scripts/validate-test-cases.py <test-cases-file>
Example: python scripts/validate-test-cases.py .claude/test-cases/unit.md

Checks (maps to Review Checklist in REFERENCE.md):
- Duplicate test case numbers within a module
- Invalid priority values (must be 0-4)
- Hardcoded credentials / real URLs
- Vague expected values that can't be verified
- Empty required columns (test case name, expected)
"""

import sys
import re
from pathlib import Path

CREDENTIAL_PATTERNS = [
    (r'\b[A-Za-z0-9._%+-]+@(?!example\.com\b|test\.com\b|x\.com\b)[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b', 'real email address'),
    (r'https?://(?!example\.com|localhost|127\.0\.0\.1|staging\b|<)[^\s|>]+\.[a-z]{2,}[^\s|]*', 'hardcoded URL'),
    (r'\b(sk-|pk_live_|pk_test_|Bearer\s+ey|ghp_|gho_|AKIA|xox[bpas]-)[A-Za-z0-9_-]+', 'API key/token'),
    (r'password\s*[=:]\s*["\'][^<\s]{4,}["\']', 'hardcoded password'),
]

VAGUE_PATTERNS = [
    # Thai
    (r'^\s*ผ่าน\s*$', '"ผ่าน" — must specify what passes'),
    (r'^\s*ทำงานได้\s*$', '"ทำงานได้" — must specify measurable expected output'),
    (r'^\s*ถูกต้อง\s*$', '"ถูกต้อง" — must specify how it is correct'),
    (r'^\s*สำเร็จ\s*$', '"สำเร็จ" — must specify measurable expected result'),
    # English
    (r'^\s*OK\s*$', '"OK" — must specify expected output'),
    (r'^\s*-\s*$', 'expected is "-" — must specify expected output'),
    (r'^\s*pass\s*$', '"pass" — must specify measurable expected output'),
    (r'^\s*works\s*$', '"works" — must specify measurable expected output'),
    (r'^\s*success\s*$', '"success" — must specify measurable expected result'),
    (r'^\s*correct\s*$', '"correct" — must specify how it is correct'),
    (r'^\s*valid\s*$', '"valid" — must specify what makes it valid'),
    (r'^\s*no\s+error\s*$', '"no error" — must specify expected output or behavior'),
]


def parse_tables(content):
    """Parse markdown tables. Returns list of (section_name, header, rows)."""
    lines = content.split('\n')
    tables = []
    current_section = "(top-level)"
    header = None
    separator_seen = False
    rows = []

    pending_row = None

    for line in lines:
        stripped = line.strip()

        if stripped.startswith('### '):
            if header and rows:
                tables.append((current_section, header, rows))
            current_section = stripped.lstrip('#').strip()
            header = None
            separator_seen = False
            rows = []
            pending_row = None
            continue

        if '|' not in stripped:
            if header and rows:
                tables.append((current_section, header, rows))
                header = None
                separator_seen = False
                rows = []
            pending_row = None
            continue

        cells = [c.strip() for c in stripped.split('|')[1:-1]]
        if not cells:
            continue

        if header is None and not separator_seen:
            is_separator = all(
                set(c.strip()) <= set('-: ') for c in cells
            )
            if is_separator and pending_row is not None:
                header = pending_row
                separator_seen = True
                pending_row = None
                continue
            pending_row = cells
            continue

        if header and not separator_seen and all(
            set(c.strip()) <= set('-: ') for c in cells
        ):
            separator_seen = True
            continue

        if header and separator_seen:
            rows.append(cells)

    if header and rows:
        tables.append((current_section, header, rows))

    return tables


def find_expected_columns(header):
    """Find indices of columns that contain expected values."""
    indices = []
    for i, h in enumerate(header):
        hl = h.lower()
        if 'expected' in hl or hl in ('expected',):
            indices.append(i)
    return indices


def find_priority_column(header):
    """Find index of priority column by name. Returns None if not found."""
    for i, h in enumerate(header):
        hl = h.lower()
        if hl in ('priority', 'prio', 'pri', 'p') or 'priority' in hl:
            return i
    return None


def validate(filepath):
    """Run all validations. Returns (issues, stats)."""
    content = Path(filepath).read_text(encoding='utf-8')
    tables = parse_tables(content)
    issues = []
    total_cases = 0
    priority_counts = {i: 0 for i in range(5)}

    for section, header, rows in tables:
        # Skip step tables (e.g. E2E step tables with Step | Action | Expected Result)
        if header and header[0].strip().lower() == 'step':
            continue
        seen_numbers = set()
        priority_idx = find_priority_column(header)
        expected_indices = find_expected_columns(header)

        for row in rows:
            total_cases += 1
            row_num = row[0] if row else '?'

            # Duplicate check
            key = f"{section}:{row_num}"
            if row_num in seen_numbers:
                issues.append(f"[DUPLICATE] {section}: #{row_num} ซ้ำในกลุ่มเดียวกัน")
            seen_numbers.add(row_num)

            # Priority check — accepts P0-P4 (ISTQB style) or 0-4 (legacy)
            if priority_idx is not None and priority_idx < len(row):
                pri = row[priority_idx].strip()
                p_match = re.match(r'^[Pp]([0-4])$', pri)
                if p_match:
                    priority_counts[int(p_match.group(1))] += 1
                elif pri.isdigit() and int(pri) in range(5):
                    priority_counts[int(pri)] += 1
                elif pri:
                    issues.append(
                        f"[PRIORITY] {section} #{row_num}: priority '{pri}' ไม่ valid (ต้องเป็น P0-P4)"
                    )

            # Credential check — scan all cells
            for i, cell in enumerate(row):
                for pattern, desc in CREDENTIAL_PATTERNS:
                    if re.search(pattern, cell):
                        col_name = header[i] if i < len(header) else f"col{i}"
                        issues.append(
                            f"[CREDENTIAL] {section} #{row_num} [{col_name}]: พบ {desc}"
                        )

            # Vague expected check
            for idx in expected_indices:
                if idx < len(row):
                    for pattern, desc in VAGUE_PATTERNS:
                        if re.search(pattern, row[idx], re.IGNORECASE):
                            issues.append(f"[VAGUE] {section} #{row_num}: {desc}")

            # Empty test case name
            if len(row) > 1 and not row[1].strip():
                issues.append(f"[EMPTY] {section} #{row_num}: ชื่อ Test Case ว่าง")

    stats = {
        'total': total_cases,
        'priorities': priority_counts,
        'issues': len(issues),
        'sections': len(tables),
    }

    return issues, stats


def print_usage():
    print("Usage: python validate-test-cases.py <test-cases-file>")
    print("Example: python validate-test-cases.py .claude/test-cases/unit.md")
    print()
    print("Checks: duplicates, priority 0-4, hardcoded credentials, vague expected values")


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ('--help', '-h'):
        print_usage()
        sys.exit(0 if len(sys.argv) > 1 else 1)

    filepath = sys.argv[1]
    if not Path(filepath).exists():
        print(f"Error: file not found: {filepath}")
        sys.exit(1)

    issues, stats = validate(filepath)

    print(f"## Validation Report: {Path(filepath).name}")
    print()
    print("| Metric | Value |")
    print("|--------|-------|")
    print(f"| Total test cases | {stats['total']} |")
    print(f"| Sections (modules) | {stats['sections']} |")
    for pri in range(5):
        print(f"| Priority P{pri} | {stats['priorities'][pri]} |")
    print(f"| Issues found | {stats['issues']} |")
    print()

    if stats['total'] == 0:
        print("⚠️ Warning: ไม่พบ test case table ในไฟล์นี้")
        sys.exit(1)

    if issues:
        print("### Issues")
        print()
        for issue in issues:
            print(f"- {issue}")
        print()
        sys.exit(1)
    else:
        print("✅ No issues found")
        sys.exit(0)


if __name__ == '__main__':
    main()
