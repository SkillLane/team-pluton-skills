# Review-TC overlay (PYR)

Read only by `/tc-pyr xxx review` (the `tc-review-workflow` skill with this overlay). Review one ticket's TCs against **the ticket details** (AC/EC, business rules, wording, scope) plus the PYR rules in [pyr.md](pyr.md). The review writes nothing and posts no Jira comment. Fixable findings become a fix proposal; after explicit Approve they are applied to all four places (the `update` flow, sheet per [sheet-format.md](sheet-format.md)). Findings that need the PO are never applied.

## Sources
1. **Ticket: the only source** for behavior, rules, flow, scope and every UI text (pyr.md "Source rule"). A TC with the ticket's wording is correct; wording the ticket does not state is a finding.
2. **Figma / PRD:** only if linked; absent = absent, never ask. Disagreement with the ticket = a mismatch for the PO, no winner.
3. **Prototype:** never opened, never cited, never a reference for a finding.
4. **Scope:** a TC for an AC/EC under "ไม่อยู่ใน ticket นี้:", or for behavior the details give to another card (`PYR-yyy`), is a finding (cut it); so is a TC for a beyond-scope AC/EC the user did not include.

## What to check (every TC, against the ticket)
- **Steps** follow the AC/EC in a doable order; elements named as the ticket names them.
- **Expected Result** matches the AC/EC, in the ticket's wording.
- **Test Data** matches the ticket's values, limits and rules; each account named by a `Role` that exists in `Account Test` (pyr.md "Test accounts"), no e-mail or password.
- **Coverage:** every in-scope AC/EC and business rule has a TC.
- **Format:** pyr.md "TC format rules" (run `scripts/check_tc.py` first).
- **QA-executable:** pyr.md "QA-executable TCs".
- **Plan:** one Test plan titled `PYR-xxx <ticket name>` with exactly the ticket's cases; Qase, sheet and tracking row match.

## Findings
One line each: TC ID, the quoted TC text, the ticket quote it is judged against.

| Class | Meaning | Fix |
|---|---|---|
| TC vs ticket | Contradicts an AC/EC, rule or value | Change the TC to follow the ticket |
| Wording | UI text differs from, or is not stated in, the ticket | Use the ticket's wording; ticket silent → ask the PO |
| Coverage gap | In-scope AC/EC or rule has no TC | Add a TC |
| Not in ticket | TC covers something the ticket does not state | Cut it, or ask the PO if it may be a missing AC/EC |
| Ticket unclear | Ticket silent, self-contradicting or without a value | Not a TC defect; list for the PO, TC keeps the ticket's words |
| Not QA-executable | Step or Expected needs the DB or cannot be done by QA with UI / DevTools | Rewrite to a visible check; DB-only → cut and say so. Never a PO question |
| Format / plan | Breaks a format or plan rule | Fix as the rule says |

Every question (Ticket unclear, Not in ticket, Wording with a silent ticket, open scope) carries its source label first (pyr.md "Source label"). Report **Good** vs **Need Improve** with counts per class, short. Never rewrite a TC silently; every change goes through the Approve gate.
