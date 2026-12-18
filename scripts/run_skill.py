#!/usr/bin/env python3
"""Python runner and input validator for web-micro-animations-motion."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "009",
  "slug": "web-micro-animations-motion",
  "title": "60fps UI Micro-Interactions and Reduced-Motion Transitions",
  "description": "Crafts smooth 60fps UI transitions and micro-interactions using GPU-composited properties, CSS/Motion primitives, FLIP layout animations, and strict `prefers-reduced-motion` accessibility support.",
  "category": "Frontend & Web Engineering",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Interaction Targets",
      "detail": "List of UI elements (drawers, cards, tabs, lists) and their trigger events (mount, unmount, hover, reorder)."
    },
    {
      "field": "Animation Stack",
      "detail": "Pure CSS Transitions/Animations, View Transitions API, WAAPI, or Framer Motion / Motion."
    },
    {
      "field": "Performance Target",
      "detail": "Target frame rate (60fps/120fps) and lowest-spec target device class."
    },
    {
      "field": "Accessibility Policy",
      "detail": "Behavior required when `prefers-reduced-motion: reduce` is active."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Audit Existing Animations for Layout Thrashing",
      "actions": [
        "Inspect animations in Chrome DevTools Performance / Rendering ('Paint flashing' and 'Layout Shift Regions') to spot layout-triggering properties.",
        "Replace `height`/`top`/`left` animations with `transform: translate3d(...)`, `scale(...)`, or CSS Grid `grid-template-rows: 0fr -> 1fr` patterns where needed."
      ]
    },
    {
      "stepTitle": "Establish Motion Tokens and Easing Curves",
      "actions": [
        "Define consistent duration tokens (`--duration-fast: 150ms`, `--duration-normal: 240ms`) and easing curves (enter decel, exit accel, standard).",
        "Avoid `transition: all`, which unintentionally animates layout or color properties and hurts performance."
      ]
    },
    {
      "stepTitle": "Implement Interruptible Enter/Exit and Layout Transitions",
      "actions": [
        "Handle unmount animations cleanly via `AnimatePresence`, `@starting-style` + `transition-behavior: allow-discrete`, or WAAPI promises.",
        "Use FLIP (First, Last, Invert, Play) or `layoutId` for smooth shared-element tab indicators and list reordering."
      ]
    },
    {
      "stepTitle": "Enforce Reduced-Motion Accessibility",
      "actions": [
        "Wrap spatial transforms and parallax effects in `@media (prefers-reduced-motion: no-preference)` or configure `<MotionConfig reducedMotion='user'>`.",
        "Preserve non-spatial opacity feedback so reduced-motion users still perceive state changes clearly."
      ]
    },
    {
      "stepTitle": "Profile Frame Times and Memory",
      "actions": [
        "Verify zero dropped frames and zero unexpected `will-change` layer explosion in Chrome DevTools Layers panel.",
        "Test rapid toggle/interrupt clicking to confirm elements never get stuck half-open or invisible."
      ]
    }
  ],
  "rules": [
    "Compositor-Only Rule: stick to `transform` and `opacity` for 95% of UI transitions; apply `will-change` sparingly and remove it after animation completes if needed.",
    "Duration Cap: functional UI transitions (menus, tooltips, tabs) should stay between 120ms and 300ms; exits should be ~20-30% faster than entrances.",
    "Reduced Motion Mandate: every keyframe or transform transition must have a `prefers-reduced-motion: reduce` override."
  ],
  "pitfalls": [
    "Putting `will-change: transform` on hundreds of list items simultaneously, exhausting GPU texture memory on mobile.",
    "Using `transition: all 0.3s` which animates font-size, padding, or box-shadow unexpectedly during responsive resize.",
    "Blocking pointer events during exit animations without handling rapid re-open clicks."
  ],
  "checklist": [
    "Centralized duration and easing tokens.",
    "Compositor-friendly micro-interaction implementations without `transition: all`.",
    "Verified `prefers-reduced-motion: reduce` behavior across all animated components.",
    "DevTools trace confirming 60fps frames and clean rapid-interrupt handling."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
