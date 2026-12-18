#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="009"
SKILL_SLUG="web-micro-animations-motion"
REPO_URL="https://github.com/vbc-official/web-micro-animations-motion.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Interaction Targets" "List of UI elements (drawers, cards, tabs, lists) and their trigger events (mount, unmount, hover, reorder)."
  printf '  - %s: %s\n' "Animation Stack" "Pure CSS Transitions/Animations, View Transitions API, WAAPI, or Framer Motion / Motion."
  printf '  - %s: %s\n' "Performance Target" "Target frame rate (60fps/120fps) and lowest-spec target device class."
  printf '  - %s: %s\n' "Accessibility Policy" "Behavior required when `prefers-reduced-motion: reduce` is active."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Centralized duration and easing tokens."
  printf '%s\n' "2. [ ] Compositor-friendly micro-interaction implementations without `transition: all`."
  printf '%s\n' "3. [ ] Verified `prefers-reduced-motion: reduce` behavior across all animated components."
  printf '%s\n' "4. [ ] DevTools trace confirming 60fps frames and clean rapid-interrupt handling."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Audit Existing Animations for Layout Thrashing"
  printf '   - %s\n' "Inspect animations in Chrome DevTools Performance / Rendering ('Paint flashing' and 'Layout Shift Regions') to spot layout-triggering properties."
  printf '   - %s\n' "Replace `height`/`top`/`left` animations with `transform: translate3d(...)`, `scale(...)`, or CSS Grid `grid-template-rows: 0fr -> 1fr` patterns where needed."
  printf '%s\n' "2. Establish Motion Tokens and Easing Curves"
  printf '   - %s\n' "Define consistent duration tokens (`--duration-fast: 150ms`, `--duration-normal: 240ms`) and easing curves (enter decel, exit accel, standard)."
  printf '   - %s\n' "Avoid `transition: all`, which unintentionally animates layout or color properties and hurts performance."
  printf '%s\n' "3. Implement Interruptible Enter/Exit and Layout Transitions"
  printf '   - %s\n' "Handle unmount animations cleanly via `AnimatePresence`, `@starting-style` + `transition-behavior: allow-discrete`, or WAAPI promises."
  printf '   - %s\n' "Use FLIP (First, Last, Invert, Play) or `layoutId` for smooth shared-element tab indicators and list reordering."
  printf '%s\n' "4. Enforce Reduced-Motion Accessibility"
  printf '   - %s\n' "Wrap spatial transforms and parallax effects in `@media (prefers-reduced-motion: no-preference)` or configure `<MotionConfig reducedMotion='user'>`."
  printf '   - %s\n' "Preserve non-spatial opacity feedback so reduced-motion users still perceive state changes clearly."
  printf '%s\n' "5. Profile Frame Times and Memory"
  printf '   - %s\n' "Verify zero dropped frames and zero unexpected `will-change` layer explosion in Chrome DevTools Layers panel."
  printf '   - %s\n' "Test rapid toggle/interrupt clicking to confirm elements never get stuck half-open or invisible."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Compositor-Only Rule: stick to `transform` and `opacity` for 95% of UI transitions; apply `will-change` sparingly and remove it after animation completes if needed."
  printf '  * %s\n' "Duration Cap: functional UI transitions (menus, tooltips, tabs) should stay between 120ms and 300ms; exits should be ~20-30% faster than entrances."
  printf '  * %s\n' "Reduced Motion Mandate: every keyframe or transform transition must have a `prefers-reduced-motion: reduce` override."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
