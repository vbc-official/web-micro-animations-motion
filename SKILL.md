---
name: web-micro-animations-motion
description: >-
  Use when: Adding responsive state transitions for drawers, modals, accordions, tabs, toasts, and hover/press feedback. Crafts smooth 60fps UI transitions and micro-interactions using GPU-composited properties, CSS/Motion primitives, FLIP layout animations, and strict `prefers-reduced-motion` accessibility support. Produces: Centralized duration and easing tokens. | Kích hoạt khi cần: Vi tương tác UI 60fps và Chuyển động Hỗ trợ Reduced-Motion - Tạo hiệu ứng chuyển cảnh UI và vi tương tác mượt mà 60fps bằng thuộc tính GPU-composited, FLIP layout animations và hỗ trợ đầy đủ prefers-reduced-motion..
---

# 60fps UI Micro-Interactions and Reduced-Motion Transitions (Vi tương tác UI 60fps và Chuyển động Hỗ trợ Reduced-Motion)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Frontend & Web Engineering | **Repository:** `vbc-official/web-micro-animations-motion`
> **VI Summary:** Tạo hiệu ứng chuyển cảnh UI và vi tương tác mượt mà 60fps bằng thuộc tính GPU-composited, FLIP layout animations và hỗ trợ đầy đủ prefers-reduced-motion.

## 1. When to Use / Khi nào kích hoạt
- Adding responsive state transitions for drawers, modals, accordions, tabs, toasts, and hover/press feedback.
- Fixing janky or stuttery animations caused by animating layout-triggering CSS properties.
- Implementing shared-element or list-reorder transitions without sacrificing frame rate on mid-tier mobile devices.
- Auditing an app for vestibular accessibility and `prefers-reduced-motion` compliance.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Animate exclusively GPU-composited properties (`transform`, `opacity`, `clip-path`, `filter`) whenever possible; never animate `width`, `height`, `top`, `left`, or `margin`.
- Respect `prefers-reduced-motion: reduce` globally by replacing spatial movement with instant state changes or gentle opacity crossfades.
- Keep UI micro-interactions brisk (120ms-250ms) with natural easing (`cubic-bezier(0.22, 1, 0.36, 1)`) so motion feels snappy rather than sluggish.
- Allow user interruptions: animations must smoothly redirect mid-flight when a user clicks or hovers rapidly.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Interaction Targets** | List of UI elements (drawers, cards, tabs, lists) and their trigger events (mount, unmount, hover, reorder). |
| **Animation Stack** | Pure CSS Transitions/Animations, View Transitions API, WAAPI, or Framer Motion / Motion. |
| **Performance Target** | Target frame rate (60fps/120fps) and lowest-spec target device class. |
| **Accessibility Policy** | Behavior required when `prefers-reduced-motion: reduce` is active. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Compositor-Only Rule: stick to `transform` and `opacity` for 95% of UI transitions; apply `will-change` sparingly and remove it after animation completes if needed.
- Duration Cap: functional UI transitions (menus, tooltips, tabs) should stay between 120ms and 300ms; exits should be ~20-30% faster than entrances.
- Reduced Motion Mandate: every keyframe or transform transition must have a `prefers-reduced-motion: reduce` override.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Putting `will-change: transform` on hundreds of list items simultaneously, exhausting GPU texture memory on mobile.
- [!] Using `transition: all 0.3s` which animates font-size, padding, or box-shadow unexpectedly during responsive resize.
- [!] Blocking pointer events during exit animations without handling rapid re-open clicks.

### Verification Checklist
- [ ] Centralized duration and easing tokens.
- [ ] Compositor-friendly micro-interaction implementations without `transition: all`.
- [ ] Verified `prefers-reduced-motion: reduce` behavior across all animated components.
- [ ] DevTools trace confirming 60fps frames and clean rapid-interrupt handling.
