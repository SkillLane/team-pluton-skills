#!/usr/bin/env python3
"""Check coverage criteria gaps in test-cases file.

Usage: python scripts/check-coverage.py <test-cases-file>
Example: python scripts/check-coverage.py .claude/test-cases/unit.md

Maps to Coverage Criteria in REFERENCE.md:
- Happy path
- Edge cases
- Error cases
- Boundary values
- Regression cases

Exit code 0 = all covered, 1 = gaps found.
"""

import sys
import re
from pathlib import Path

COVERAGE_CATEGORIES = {
    'happy_path': {
        'label': 'Happy path',
        'description': 'input ปกติ ทำงานถูกต้อง',
        'patterns': [
            r'ปกติ', r'สำเร็จ', r'valid\b', r'success', r'normal',
            r'happy', r'correct', r'ถูก(ต้อง|format)', r'credential\s+ถูก',
        ],
    },
    'edge_cases': {
        'label': 'Edge cases',
        'description': 'ค่าขอบ (0, empty, null, max, min, ค่าซ้ำ)',
        'patterns': [
            r'\b0\b(?!\s*(ms|s|%|error|ข้อ))', r'\bempty\b', r'\bnull\b',
            r'ว่าง', r'ซ้ำ', r'edge', r'\bundefined\b', r'duplicate',
            r'ไม่มีข้อมูล', r'ไม่มี\s*match', r'leading\s*zero', r'cache',
            r'idempoten', r'empty\s*(array|string|dataset|list)',
        ],
    },
    'error_cases': {
        'label': 'Error cases',
        'description': 'input ผิด, ขาด permission, service ล่ม',
        'patterns': [
            r'\berror\b', r'\bfail\b', r'reject', r'ผิด', r'\binvalid\b',
            r'unauthorized', r'\bthrow\b', r'exception', r'ไม่มี\s*auth',
            r'wrong', r'locked', r'expired', r'ไม่ถูก', r'ไม่ครบ',
            r'\bmissing\b', r'ไม่อนุญาต', r'ไม่ตอบ', r'timeout',
            r'ติดลบ', r'401', r'403', r'400', r'404', r'500',
        ],
    },
    'boundary_values': {
        'label': 'Boundary values',
        'description': 'ค่าชายแดนของ range ที่รองรับ',
        'patterns': [
            r'limit', r'boundary', r'\bmax\b', r'overflow', r'เกิน',
            r'ยาวเกิน', r'ใหญ่เกิน', r'สูงสุด', r'ต่ำสุด', r'\bmin\b',
            r'MAX_SAFE', r'peak', r'batch\s*size', r'999+', r'ค่า\s*max',
        ],
    },
    'regression': {
        'label': 'Regression cases',
        'description': 'กรณีที่เคยพังมาก่อน (ถ้ามี)',
        'patterns': [
            r'regression', r'เคยพัง', r'เคย\s*fail', r'\bbug\b',
            r'\bpatch\b', r'\bhotfix\b', r'แก้แล้ว', r'เคย\s*break',
        ],
    },
}


def extract_test_texts(content):
    """Extract all text from table data rows for keyword matching."""
    texts = []
    lines = content.split('\n')
    in_table_body = False

    for line in lines:
        stripped = line.strip()

        if '|' in stripped and all(
            set(c.strip()) <= set('-: ') for c in stripped.split('|')[1:-1] if c.strip()
        ):
            in_table_body = True
            continue

        if in_table_body and '|' in stripped:
            cells = [c.strip() for c in stripped.split('|')[1:-1]]
            if cells:
                texts.append(' '.join(cells))
        elif in_table_body and '|' not in stripped:
            in_table_body = False

    return texts


def check_coverage(filepath):
    """Check which coverage categories are present. Returns (results, total_cases)."""
    content = Path(filepath).read_text(encoding='utf-8')
    texts = extract_test_texts(content)
    all_text = '\n'.join(texts)

    results = {}
    for key, cat in COVERAGE_CATEGORIES.items():
        matches = []
        for pattern in cat['patterns']:
            found = re.findall(pattern, all_text, re.IGNORECASE)
            matches.extend(found)

        results[key] = {
            'label': cat['label'],
            'description': cat['description'],
            'covered': len(matches) > 0,
            'match_count': len(set(matches)),
        }

    return results, len(texts)


def print_usage():
    print("Usage: python check-coverage.py <test-cases-file>")
    print("Example: python check-coverage.py .claude/test-cases/unit.md")
    print()
    print("Checks 5 coverage categories: happy path, edge cases, error cases,")
    print("boundary values, regression cases")


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ('--help', '-h'):
        print_usage()
        sys.exit(0 if len(sys.argv) > 1 else 1)

    filepath = sys.argv[1]
    if not Path(filepath).exists():
        print(f"Error: file not found: {filepath}")
        sys.exit(1)

    results, total = check_coverage(filepath)
    covered = sum(1 for r in results.values() if r['covered'])
    total_cats = len(results)

    print(f"## Coverage Check: {Path(filepath).name}")
    print()
    print(f"Total test cases scanned: {total}")
    print()
    print("| Category | Status | Matches |")
    print("|----------|--------|---------|")
    for r in results.values():
        status = '✅' if r['covered'] else '❌ MISSING'
        print(f"| {r['label']} | {status} | {r['match_count']} |")
    print()
    print(f"**Coverage: {covered}/{total_cats}**")

    missing = [r for r in results.values() if not r['covered']]
    required_missing = [r for r in missing if r['label'] != 'Regression cases']
    info_missing = [r for r in missing if r['label'] == 'Regression cases']

    if info_missing:
        print()
        print("### Info — ถ้ามี known regression ควรเพิ่ม:")
        print()
        for r in info_missing:
            print(f"- **{r['label']}** — {r['description']}")

    if required_missing:
        print()
        print("### Missing — MUST เพิ่ม test case:")
        print()
        for r in required_missing:
            print(f"- **{r['label']}** — {r['description']}")

    if required_missing:
        sys.exit(1)
    else:
        print()
        print("✅ ครอบคลุมทุก coverage category")
        sys.exit(0)


if __name__ == '__main__':
    main()
