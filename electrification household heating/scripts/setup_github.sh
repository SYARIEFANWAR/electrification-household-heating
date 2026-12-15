#!/usr/bin/env bash
# Creates labels, milestones M0-M6 and the seed issues in the current GitHub repo.
#
# Prerequisites: GitHub CLI (`gh`), logged in (`gh auth login`), run from inside the cloned repo.
# Usage:
#   DRY_RUN=1 ./scripts/setup_github.sh        # only print what would happen
#   START_DATE=2026-12-14 \
#   ASSIGNEE_HOUSE=user1 ASSIGNEE_HEAT=user2 ASSIGNEE_PM=SYARIEFANWAR \
#   ./scripts/setup_github.sh
# Safe to re-run: existing milestones and issues (same title) are skipped.
set -euo pipefail

START_DATE="${START_DATE:-2026-12-14}"      # Monday of week 1
DRY_RUN="${DRY_RUN:-0}"
ASSIGNEE_HOUSE="${ASSIGNEE_HOUSE:-}"
ASSIGNEE_HEAT="${ASSIGNEE_HEAT:-}"
ASSIGNEE_PM="${ASSIGNEE_PM:-SYARIEFANWAR}"
HERE="$(cd "$(dirname "$0")" && pwd)"
TSV="$HERE/seed_issues.tsv"

run() { if [ "$DRY_RUN" = "1" ]; then printf '[dry-run]'; printf ' %q' "$@"; echo; else "$@" </dev/null; fi; }

add_days() {  # add_days N  -> date (YYYY-MM-DD) = START_DATE + N days
  if date -d "$START_DATE + $1 days" +%Y-%m-%d 2>/dev/null; then return; fi
  if command -v gdate >/dev/null 2>&1; then gdate -d "$START_DATE + $1 days" +%Y-%m-%d; return; fi
  date -j -v+"$1"d -f %Y-%m-%d "$START_DATE" +%Y-%m-%d   # macOS / BSD
}

if [ "$DRY_RUN" = "1" ]; then REPO="OWNER/REPO"; else REPO="$(gh repo view --json nameWithOwner -q .nameWithOwner)"; fi
echo "Repo: $REPO   Start date: $START_DATE   Dry run: $DRY_RUN"

# ---- Labels --------------------------------------------------------------
declare -a LABELS=(
  "role:house|1D76DB|Peran 1: Modeler Termal Rumah"
  "role:heating|D93F0B|Peran 2: Modeler Sistem Pemanas"
  "role:integration|0E8A16|Peran 3: Integrator, Analis, PM"
  "type:task|C5DEF5|Tugas"
  "type:blocker|B60205|Blocker"
  "type:interface-change|FBCA04|Perubahan antarmuka"
  "priority:must|B60205|Wajib"
  "priority:should|FBCA04|Sebaiknya"
  "priority:could|0E8A16|Jika sempat"
  "status:blocked|000000|Terhambat"
  "needs-review|5319E7|Menunggu cross-review"
)
for l in "${LABELS[@]}"; do
  IFS='|' read -r name color desc <<<"$l"
  run gh label create "$name" --color "$color" --description "$desc" --force
done

# ---- Milestones (title | description | end-of-week number) ---------------
declare -a MS_TITLE=(
  "M0 Kickoff and Setup" "M1 Model Foundations" "M2 Walking Skeleton"
  "M3 Detailed Models" "M4 Integration and Scenarios" "M5 Analysis and Recommendations" "M6 Finalization and Release")
declare -a MS_DESC=(
  "Repo, charter, tools, assumptions, official task mapping"
  "House v0.1, heater v0.1, stubs, interface contract v1.0 frozen"
  "End-to-end closed-loop simulation and KPI computation"
  "House v1.0 and heating system v1.0, each validated alone"
  "Integrated model, scenario matrix, validation V1-V7"
  "KPIs, sensitivity, recommendations, report draft"
  "Final report, demo, reproducibility test, release v1.0")
declare -a MS_WEEK=(1 3 4 7 9 11 12)

if [ "$DRY_RUN" = "1" ]; then EXISTING=""; else EXISTING="$(gh api "repos/$REPO/milestones?state=all&per_page=100" -q '.[].title')"; fi
for i in "${!MS_TITLE[@]}"; do
  title="${MS_TITLE[$i]}"
  due="$(add_days $(( MS_WEEK[i]*7 - 3 )))"     # Friday of that week
  if grep -Fxq "$title" <<<"$EXISTING"; then echo "milestone exists: $title"; continue; fi
  run gh api -X POST "repos/$REPO/milestones" -f title="$title" -f description="${MS_DESC[$i]}" -f due_on="${due}T17:00:00Z"
done

# ---- Issues ----------------------------------------------------------------
if [ "$DRY_RUN" = "1" ]; then EXISTING_ISSUES=""; else EXISTING_ISSUES="$(gh issue list --state all --limit 500 --json title -q '.[].title')"; fi
DOD=$'\n\n**Definition of Done**\n- [ ] Berjalan dari sesi MATLAB baru\n- [ ] Hasil (grafik atau angka) terlampir\n- [ ] Di-review rekan\n- [ ] Sesuai kontrak antarmuka'

while IFS='|' read -r ms role prio title body <&3; do
  [[ -z "${ms// }" || "$ms" == \#* ]] && continue
  case "$role" in
    house) rl="role:house";       who="$ASSIGNEE_HOUSE"; tag="HOUSE" ;;
    heat)  rl="role:heating";     who="$ASSIGNEE_HEAT";  tag="HEAT" ;;
    pm)    rl="role:integration"; who="$ASSIGNEE_PM";    tag="PM" ;;
    *)     rl="";                 who="";                tag="ALL" ;;
  esac
  full_title="[M$ms][$tag] $title"
  if grep -Fxq "$full_title" <<<"$EXISTING_ISSUES"; then echo "issue exists: $full_title"; continue; fi
  labels="type:task,priority:$prio"; [ -n "$rl" ] && labels="$labels,$rl"
  args=(gh issue create --title "$full_title" --body "$(printf '%b' "$body")$DOD" --label "$labels" --milestone "${MS_TITLE[$ms]}")
  [ -n "$who" ] && args+=(--assignee "$who")
  run "${args[@]}"
done 3< "$TSV"
echo "Done."
