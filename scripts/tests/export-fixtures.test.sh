#!/usr/bin/env bash
# T1 (Spec: pyrite-sync, all rules): the export fixtures build, and each variant differs from `good` by exactly the
# defect it promises. Later task tests (T2-T5) run the export against these trees.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
LINKS="$(dirname "$0")/export-lib-links.py"

# t_tmp in $(...) would register the dir in a subshell and the EXIT trap would never remove it
D=$(mktemp -d) || exit 2
T_TMPS+=("$D")

for v in $EXPORT_VARIANTS; do
  if make_export_root "$D/$v" "$v"; then t_ok "make_export_root $v"; else t_bad "make_export_root $v"; fi
done
t_check "unknown variant is refused" bash -c ". '$(dirname "$0")/lib.sh'; . '$(dirname "$0")/export-lib.sh'; ! make_export_root '$D/x' nope 2>/dev/null"
G=$D/good/.claude

# --- good: the shape the real repo has today
t_check "good: manifest has the importer's schema (helix + manual_maker, no ols_qa key, Helix skills only)" python3 -c "
import json,sys; m=json.load(open('$D/good/scripts/import/manifest.json'))
src={s['name']:s['source'] for s in m['skills']}
sys.exit(0 if sorted(m)==['helix','manual_maker','skills'] and set(src.values())=={'helix'} and src.get('tc-fe-prep-workflow')=='helix' and 'smoke-test-workflow' not in src else 1)"
t_check "good: every manifest skill has a SKILL.md with name = folder and a description" python3 -c "
import json,os,re,sys; m=json.load(open('$D/good/scripts/import/manifest.json')); bad=[]
for s in m['skills']:
    p='$G/skills/'+s['name']+'/SKILL.md'
    t=open(p).read() if os.path.isfile(p) else ''
    if not (t.startswith('---\n') and re.search(r'^name: '+re.escape(s['name'])+r'$',t,re.M) and re.search(r'^description: \S',t,re.M)): bad.append(s['name'])
print(bad); sys.exit(1 if bad else 0)"
t_check "good: Helix procedure and commands present" bash -c "
  test -f '$G/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md' && test -f '$G/commands/eng-qa.md' \
  && test -f '$G/commands/eng-qa-tc-fe-prep.md'"
t_check "good R6: attribution to rewrite (Helix blob URL + source prose)" bash -c "
  grep -q 'https://github.com/Thitic9203/helix/blob/' '$G/docs/DOC-MAP.md' && grep -q 'copied from the Helix repo' '$G/references/agent-entry.md'"
t_check "good R7: identifiers to keep sit next to attribution" bash -c "
  grep -q 'helix-session-constraints.md' '$G/docs/DOC-MAP.md' && test -f '$G/references/helix-session-constraints.md' \
  && grep -q 'Start with the Helix menu' '$G/references/agent-entry.md' \
  && grep -q 'skills/helix/' '$G/skills/helix/SKILL.md' && grep -q 'HELIX_PROACTIVE' '$G/skills/helix/SKILL.md' \
  && grep -q '@helix' '$G/skills/helix/SKILL.md' && grep -q 'The Helix router' '$G/skills/helix/SKILL.md' \
  && grep -q 'src=helix via=helix-menu' '$G/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md'"
t_check "good R8: rows 8/10 and menu options 8/10 in Helix's own workspace-only wording" bash -c "
  grep -qF '| 8 | Content Takedown | \`content-takedown-workflow\` (workspace only) |' '$G/references/skill-routing.md' \
  && grep -qF '| 10 | Smoke Test | \`smoke-test-workflow\` (workspace only) |' '$G/references/skill-routing.md' \
  && grep -qF 'Rows 8 and 10 are not shipped in helix: where a workspace does not ship them' '$G/references/skill-routing.md' \
  && grep -qxF '8. **Content Takedown** (workspace only)' '$G/references/menu-text.md' && grep -qxF '10. **Smoke Test** (workspace only)' '$G/references/menu-text.md'"
t_check "good R11 exclusion check: OLS files on disk with no manifest entry (must not be exported)" bash -c "
  test -f '$G/skills/smoke-test-workflow/SKILL.md' && test -f '$G/commands/eng-qa-smoke-test.md' && test -f '$G/references/ols-project-guide.md'"
t_check "good: link forms present (title, angle, reference definition)" bash -c "
  grep -q '\"skill\")' '$G/commands/eng-qa-tc-fe-prep.md' && grep -q '<../procedures/tc-fe-prep-workflow/WORKFLOW.md>' '$G/skills/tc-fe-prep-workflow/SKILL.md' \
  && grep -q '^\[proc\]: ' '$G/skills/tc-fe-prep-workflow/SKILL.md'"
t_check "good: every relative link resolves (exact case)" python3 "$LINKS" "$G"

# --- the link helper itself must catch every link form it claims to read
L=$D/linkcheck
_w "$L/a.md" <<< "[t](b.md \"title\") <c.md> [r][x]"
_w "$L/b.md" <<< "ok"; _w "$L/c.md" <<< "ok"
printf '\n[x]: b.md\n' >> "$L/a.md"
t_check "links helper: all forms resolve -> exit 0" python3 "$LINKS" "$L"
_links_exit() { local out rc; out=$(python3 "$LINKS" "$1"); rc=$?; [ "$rc" -eq 1 ] && printf '%s\n' "$out" | grep -qF "$2"; }
for form in '[t](missing.md "title")' "[t](missing.md 'title')" '[t](missing.md (title))' '<missing.md>' '[t](<missing.md>)' 'see [r][y]
[y]: missing.md' '[t](B.md)'; do
  rm -rf "$L/bad"; _w "$L/bad/a.md" <<< "$form"; _w "$L/bad/b.md" <<< "ok"
  want=missing.md; [ "$form" = '[t](B.md)' ] && want=B.md
  t_check "links helper: exit 1 naming the target for: ${form%%$'\n'*}" _links_exit "$L/bad" "$want"
done
t_check "links helper: wrong path is a usage error (exit 2), not 'broken'" bash -c "python3 '$LINKS' '$D/nope' 2>/dev/null; test \$? -eq 2"
rm -rf "$L/skip"; _w "$L/skip/a.md" <<'EOF'
Example only:
```
[x](path/to/yours.md)
```
Note.[^1]

[^1]: some text, not a path
EOF
t_check "links helper: fenced code and footnotes are not links -> exit 0" python3 "$LINKS" "$L/skip"
rm -rf "$L/up"; _w "$L/up/in/a.md" <<< "[t](../Out.md)"; _w "$L/up/out.md" <<< "ok"
t_check "links helper: case mismatch outside the checked dir -> exit 1" _links_exit "$L/up/in" "../Out.md"

# --- each defect variant = good + exactly one change
_changed() { # variant -> sorted paths that differ from good (files, or a whole dir present on one side only)
  python3 - "$D/good" "$D/$1" <<'PY'
import filecmp, os, sys
a, b = sys.argv[1], sys.argv[2]
out = []
def walk(rel):
    la, lb = set(os.listdir(os.path.join(a, rel))), set(os.listdir(os.path.join(b, rel)))
    out.extend(os.path.join(rel, n) for n in la ^ lb)  # present on one side only (file or whole dir)
    for n in sorted(la & lb):
        pa, pb, r = os.path.join(a, rel, n), os.path.join(b, rel, n), os.path.join(rel, n)
        if os.path.isdir(pa) and os.path.isdir(pb):
            walk(r)
        elif os.path.isdir(pa) or os.path.isdir(pb) or not filecmp.cmp(pa, pb, shallow=False):
            out.append(r)  # byte compare, never size/mtime
walk("")
print("\n".join(sorted(out)))
PY
}
_expect_changed() { local got; got=$(_changed "$1"); [ "$got" = "$2" ] || { echo "got: $got"; return 1; }; }
t_check "leak: only menu-text.md differs" _expect_changed leak ".claude/references/menu-text.md"
t_check "leak: a Helix release URL the rules do not know" grep -qx 'Upstream releases: https://github.com/Thitic9203/helix/releases' "$D/leak/.claude/references/menu-text.md"
t_check "broken-link: only agent-entry.md differs" _expect_changed broken-link ".claude/references/agent-entry.md"
t_check "broken-link: links helper exits 1 naming agent-entry.md" _links_exit "$D/broken-link/.claude" "references/agent-entry.md: ../references/does-not-exist.md"
for v in no-frontmatter no-description name-mismatch missing-skill-md; do
  t_check "$v: only catch-ai-workflow/SKILL.md differs" _expect_changed "$v" ".claude/skills/catch-ai-workflow/SKILL.md"
done
K=skills/catch-ai-workflow/SKILL.md
t_check "no-frontmatter: file exists, first line is not ---, body kept" bash -c "
  test -f '$D/no-frontmatter/.claude/$K' && [ \"\$(head -1 '$D/no-frontmatter/.claude/$K')\" != '---' ] \
  && grep -q 'helix-session-constraints.md' '$D/no-frontmatter/.claude/$K'"
t_check "no-description: frontmatter kept, description gone" bash -c "
  head -1 '$D/no-description/.claude/$K' | grep -qx -- '---' && ! grep -q '^description:' '$D/no-description/.claude/$K'"
t_check "name-mismatch: name differs from folder" grep -qx 'name: catch-ai' "$D/name-mismatch/.claude/$K"
t_check "missing-skill-md: folder kept, file gone, manifest still lists it" bash -c "
  test -d '$D/missing-skill-md/.claude/skills/catch-ai-workflow' && test ! -e '$D/missing-skill-md/.claude/$K' \
  && grep -q '\"catch-ai-workflow\"' '$D/missing-skill-md/scripts/import/manifest.json'"
t_check "removed: manifest, skill and command of tc-review-workflow differ only" _expect_changed removed ".claude/commands/eng-qa-tc-review.md
.claude/skills/tc-review-workflow
helix-paths.txt
scripts/import/manifest.json"
t_check "removed: tc-review-workflow gone from manifest" bash -c "! grep -q 'tc-review-workflow' '$D/removed/scripts/import/manifest.json'"
t_check "removed: good still has tc-review-workflow" bash -c "test -f '$G/skills/tc-review-workflow/SKILL.md' && grep -q 'tc-review-workflow' '$D/good/scripts/import/manifest.json'"

t_finish
