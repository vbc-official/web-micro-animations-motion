import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
