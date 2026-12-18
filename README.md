# 60fps UI Micro-Interactions and Reduced-Motion Transitions (Vi tương tác UI 60fps và Chuyển động Hỗ trợ Reduced-Motion)

> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-micro-animations-motion` | **License:** MIT

- **EN:** Crafts smooth 60fps UI transitions and micro-interactions using GPU-composited properties, CSS/Motion primitives, FLIP layout animations, and strict `prefers-reduced-motion` accessibility support.
- **VI:** **Vi tương tác UI 60fps và Chuyển động Hỗ trợ Reduced-Motion** - Tạo hiệu ứng chuyển cảnh UI và vi tương tác mượt mà 60fps bằng thuộc tính GPU-composited, FLIP layout animations và hỗ trợ đầy đủ prefers-reduced-motion.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **60fps UI Micro-Interactions and Reduced-Motion Transitions** (**Vi tương tác UI 60fps và Chuyển động Hỗ trợ Reduced-Motion**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Adding responsive state transitions for drawers, modals, accordions, tabs, toasts, and hover/press feedback.
- Fixing janky or stuttery animations caused by animating layout-triggering CSS properties.
- Implementing shared-element or list-reorder transitions without sacrificing frame rate on mid-tier mobile devices.
- Auditing an app for vestibular accessibility and `prefers-reduced-motion` compliance.

**Sample Prompts (EN / VI):**
- *"Use `web-micro-animations-motion` to execute 60fps UI Micro-Interactions and Reduced-Motion Transitions for my current project."*
- *"Áp dụng skill `web-micro-animations-motion` (Vi tương tác UI 60fps và Chuyển động Hỗ trợ Reduced-Motion) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for 60fps UI Micro-Interactions and Reduced-Motion Transitions."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Animate exclusively GPU-composited properties (`transform`, `opacity`, `clip-path`, `filter`) whenever possible; never animate `width`, `height`, `top`, `left`, or `margin`.
- Respect `prefers-reduced-motion: reduce` globally by replacing spatial movement with instant state changes or gentle opacity crossfades.
- Keep UI micro-interactions brisk (120ms-250ms) with natural easing (`cubic-bezier(0.22, 1, 0.36, 1)`) so motion feels snappy rather than sluggish.
- Allow user interruptions: animations must smoothly redirect mid-flight when a user clicks or hovers rapidly.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Interaction Targets** | List of UI elements (drawers, cards, tabs, lists) and their trigger events (mount, unmount, hover, reorder). |
| **Animation Stack** | Pure CSS Transitions/Animations, View Transitions API, WAAPI, or Framer Motion / Motion. |
| **Performance Target** | Target frame rate (60fps/120fps) and lowest-spec target device class. |
| **Accessibility Policy** | Behavior required when `prefers-reduced-motion: reduce` is active. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Interaction Targets": "<List of UI elements (drawers, cards, tabs, lists>",
  "Animation Stack": "<Pure CSS Transitions/Animations, View Transition>",
  "Performance Target": "<Target frame rate (60fps/120fps) and lowest-spec>",
  "Accessibility Policy": "<Behavior required when `prefers-reduced-motion: >"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Audit Existing Animations for Layout Thrashing
  - Inspect animations in Chrome DevTools Performance / Rendering ('Paint flashing' and 'Layout Shift Regions') to spot layout-triggering properties.
  - Replace `height`/`top`/`left` animations with `transform: translate3d(...)`, `scale(...)`, or CSS Grid `grid-template-rows: 0fr -> 1fr` patterns where needed.

### Step 2: Establish Motion Tokens and Easing Curves
  - Define consistent duration tokens (`--duration-fast: 150ms`, `--duration-normal: 240ms`) and easing curves (enter decel, exit accel, standard).
  - Avoid `transition: all`, which unintentionally animates layout or color properties and hurts performance.

### Step 3: Implement Interruptible Enter/Exit and Layout Transitions
  - Handle unmount animations cleanly via `AnimatePresence`, `@starting-style` + `transition-behavior: allow-discrete`, or WAAPI promises.
  - Use FLIP (First, Last, Invert, Play) or `layoutId` for smooth shared-element tab indicators and list reordering.

### Step 4: Enforce Reduced-Motion Accessibility
  - Wrap spatial transforms and parallax effects in `@media (prefers-reduced-motion: no-preference)` or configure `<MotionConfig reducedMotion='user'>`.
  - Preserve non-spatial opacity feedback so reduced-motion users still perceive state changes clearly.

### Step 5: Profile Frame Times and Memory
  - Verify zero dropped frames and zero unexpected `will-change` layer explosion in Chrome DevTools Layers panel.
  - Test rapid toggle/interrupt clicking to confirm elements never get stuck half-open or invisible.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Compositor-Only Rule: stick to `transform` and `opacity` for 95% of UI transitions; apply `will-change` sparingly and remove it after animation completes if needed.
- Duration Cap: functional UI transitions (menus, tooltips, tabs) should stay between 120ms and 300ms; exits should be ~20-30% faster than entrances.
- Reduced Motion Mandate: every keyframe or transform transition must have a `prefers-reduced-motion: reduce` override.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Putting `will-change: transform` on hundreds of list items simultaneously, exhausting GPU texture memory on mobile.
- [!] Using `transition: all 0.3s` which animates font-size, padding, or box-shadow unexpectedly during responsive resize.
- [!] Blocking pointer events during exit animations without handling rapid re-open clicks.

### Verification Checklist
- [ ] Centralized duration and easing tokens.
- [ ] Compositor-friendly micro-interaction implementations without `transition: all`.
- [ ] Verified `prefers-reduced-motion: reduce` behavior across all animated components.
- [ ] DevTools trace confirming 60fps frames and clean rapid-interrupt handling.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/web-micro-animations-motion.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\web-micro-animations-motion` (Windows) or `~/.gemini/config/plugins/web-micro-animations-motion` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/web-micro-animations-motion/` into `.agents/skills/web-micro-animations-motion` or `.claude/skills/web-micro-animations-motion`.

### Repository Layout / Cấu trúc tệp
```text
web-micro-animations-motion/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/web-micro-animations-motion/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
