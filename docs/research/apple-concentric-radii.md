# Apple concentric corner radii: formula, squircles, and desktop-UI guidance

Fetched 2025-11 from primary sources. Tags: **[doc]** Apple/Figma/W3C text says it; **[inferred]** my deduction, not stated by the source.
Apple does not publish the exact clamping algorithm. Where it is silent, this says so.

## 1. Formula and edge cases

### Core rule
- Apple: "concentric shapes calculate their radius by subtracting padding from the parent's." **[doc]**
  WWDC25-356 "Get to know the new design system": https://developer.apple.com/videos/play/wwdc2025/356/
- So `inner = outer − inset`, where inset is the distance between the inner and outer edges at that corner.
- Concentric definition: the inner corner's radius "shares a common center with the containing shape's rounded corner radius." **[doc]**
  https://developer.apple.com/documentation/swiftui/concentricrectangle
- Clamping at zero: "the corner radius the system calculates may be zero. When that happens, the corner is square." **[doc]**
  Same URL. Equivalent: `inner = max(0, outer − inset)` **[inferred]**.
- The per-corner inset is the distance to that corner's container corner. A view far from a corner gets 0 there, and a view near it gets a larger radius. **[doc]**
  UIKit session: "When moving the view closer to the container's corner, its corner radius adapts automatically. When moving further away the corner radius decreases, to maintain concentricity automatically." https://developer.apple.com/videos/play/wwdc2025/284/
  So the system computes the inset per corner, not from one global padding.

### Corner styles
Three shape types are named in WWDC25-356 (https://developer.apple.com/videos/play/wwdc2025/356/): **[doc]**
- **Fixed**: constant radius.
- **Capsule**: radius is half the container's height.
- **Concentric**: radius is the parent's radius minus padding.

`ConcentricRectangle` corner styles (https://developer.apple.com/documentation/swiftui/concentricrectangle): **[doc]**
- `.concentric`: radius concentric with the container.
- `.concentric(minimum:)`: concentric, with a minimum radius.
  - Use it so the corner stays rounded even when the computed radius is 0, or when the device or window has square corners.
  - Inferred formula: `max(minimum, outer − inset)` **[inferred]**.
- `.fixed(r)`: fixed radius. `.fixed(0)` is a square corner.
- Default `ConcentricRectangle()`: every corner is individually concentric.
- Uniform initializers (`uniformTopCorners:`, `uniformBottomCorners:`, and so on): "calculate each uniform corner's radius first, then use the largest radius for each uniform corner." So linked corners share the max of their individual results.
- Mixed example from the docs: Notes-style sheet has fixed top corners (24) and concentric bottom corners.

Container resolution: **[doc]**
- `.containerShape(_:)` sets the container. https://developer.apple.com/documentation/swiftui/view/containershape(_:)
- The docs example uses `.padding().containerShape(RoundedRectangle(cornerRadius: 20))`. Children matching it get "the same container shape ... inset as appropriate."
- If the container shape isn't "concentric-capable", SwiftUI uses "an inset version of the container shape". Source: ConcentricRectangle URL above.
- With no container, `ContainerRelativeShape` falls back to a rectangle. https://developer.apple.com/documentation/swiftui/containerrelativeshape
- Container shapes can be device-screen or window corners (system sheets and popovers do this automatically).
- SwiftUI usage: `.background(.tint, in: .rect(corner: .containerConcentric))` (WWDC25-323, https://developer.apple.com/videos/play/wwdc2025/323/).

UIKit (https://developer.apple.com/documentation/uikit/uicornerconfiguration-swift.struct): **[doc]**
- `view.cornerConfiguration = .corners(radius: 12)` is fixed. `.corners(radius: .containerConcentric())` is concentric.
- `.containerConcentric(minimum:)` is "a dynamic corner radius calculated using the geometry of the view and its container limited to a minimum radius" (UICornerRadius).
- `.capsule(maximumRadius:)` rounds into a capsule, scaling with the view's size up to the max radius. With a max, the view can "break the capsule paradigm and stretch vertically with an edge" when the needed radius exceeds it.
- Squared corners are the default.
- `UIView.effectiveRadius(corner:)` returns the radius the system actually resolved. For several corners it returns the maximum.
- The WWDC25-284 talk uses `.containerRelative()` for the same idea.

HIG toolbars: standard buttons, text fields, headers and footers "have corner radii that are concentric with bar corners. If you need to create a custom component, ensure that its corner radius is also concentric with the bar's corners." **[doc]**
https://developer.apple.com/design/human-interface-guidelines/toolbars

### Stand-alone vs nested (the fallback trick)
- WWDC25-356: "use a concentric shape with a fallback radius. The concentric value adapts when nested, and the fallback kicks in when the component stands alone." **[doc]** https://developer.apple.com/videos/play/wwdc2025/356/
- This is `.concentric(minimum:)` / `containerConcentric(minimum:)`.

### Diagnosing mismatches
- WWDC25-356: "keep an eye out for corners that feel too pinched — or flared ... nested containers — like artwork in a card ... Its shape probably needs to be concentric." **[doc]**

## 2. Continuous curvature (squircle) and concentricity

### What "continuous" means
- Squircle: "The curvature of a squircle's perimeter is continuous, whereas a rounded square's is not." Apple has used this shape since iOS 7. **[doc]**
  Figma, "Desperately seeking squircles": https://www.figma.com/blog/desperately-seeking-squircles/
- Apple exposes it as `RoundedCornerStyle.continuous` ("Continuous curvature rounded rect corners", https://developer.apple.com/documentation/swiftui/roundedcornerstyle/continuous) and `CALayerCornerCurve.continuous` (https://developer.apple.com/documentation/quartzcore/calayercornercurve/continuous).
- Apple's pages give no numeric parameters for either.

### Figma's 60%
- Figma's smoothing is a single parameter ξ in [0,1]. Quote: "ξ = 0.6 just about nails the iOS shape." **[doc]** https://www.figma.com/blog/desperately-seeking-squircles/
- So "60% smoothing" is the Figma setting that approximates Apple's fixed iOS curve. It is not an Apple-published constant.
- The post says Apple's formula has quirks: it is asymmetric with a stray tiny straight segment, and it flips to a different shape when the rectangle is flattened. Figma mirrors the clean half and makes smoothing fade out gradually instead.
- Corner geometry (Figma blog + community re-implementation `figma-squircle`, https://github.com/phamfoo/figma-squircle/blob/main/src/draw.ts): **[doc/secondary]**
  - The corner is a cubic Bézier ramp that joins the straight edge (curvature 0) to a circular arc (curvature 1/R).
  - The corner consumes `p = (1 + smoothing) · R` along each edge.
  - At smoothing 0.6 and R = 20, the corner occupies 32px per edge instead of 20px.
  - When `p` exceeds the available half-edge budget, smoothing is reduced to fit. The R vs ξ budget constraint is explained in the Figma post.
  - `figma-squircle` is third-party, not Figma's own source, because Figma's renderer isn't open. Its `draw.ts` shows the `(1+ξ)R` rule.
- Figma help page for the UI feature: https://help.figma.com/hc/en-us/articles/360050986854-Adjust-corner-radius-and-smoothing

### Interaction with concentricity
- Apple documents nothing about how continuous smoothing changes the concentric formula. Its docs and talks use only `outer − inset`. **[doc: silence]**
- WWDC25-356 says to use the radius math on the shapes. The smoothing is applied on top of the shape.
- Engineering reading **[inferred]**:
  1. Compute the inner nominal radius with `R_in = max(0, R_out − inset)` and apply the same smoothing ξ to both shapes.
  2. Exact offset curves of a squircle are not squircles, so the two curves are only approximately parallel. The error is small and not visible at UI sizes.
  3. Because each smoothed corner uses `(1+ξ)·R` of edge, the inner corner uses `(1+ξ)·R_in`. The gap between the curves is not perfectly uniform at the corner transitions.
  4. Use the same style (all continuous or all circular) for both outer and inner corners. Mixing them looks wrong.

## 3. Practical guidance for QML/CSS (outer radius R, padding p, border w)

### Formula
```
inner = max(0, R − p − w)        // w = border width (0 if none), p = padding between border/edge and the child
```
- CSS already does the border half of this. W3C CSS Backgrounds 3 §4.2: "The padding edge (inner border) radius is the outer border radius minus the corresponding border thickness. In the case where this results in a negative value, the inner radius is zero ... Likewise the content edge radius is the padding edge radius minus the corresponding padding, or if that is negative, zero." **[doc]** https://www.w3.org/TR/css-backgrounds-3/#corner-shaping
  - Same rule as Apple's, with zero clamping. In CSS you only subtract `p` for children inside the padding box, because the browser already subtracts `w`.
  - The spec warns that in the clamped case the inner curve's center no longer coincides with the outer one.
- In QML, `Rectangle.radius` is not auto-derived. Compute it from the outer rectangle yourself. A child's `radius` must use `R − w − p`, not `R − p`.
- Apple's metric is the geometric inset from the container edge, so inset = `w + p` for a child inside a bordered, padded container. (Apple's text uses "padding"; the border handling follows from the geometry **[inferred]**.)
- With a border drawn inside the outer rectangle, the border's own inner edge has radius `R − w`. A QML child sitting on the border's inner edge (p = 0) should use `R − w`.
- Per-corner insets: if a child touches only some of the container's corners (for example a toolbar button near a top corner only), Apple uses each corner's own inset. Per corner, `radius_i = max(0, R − inset_i)`.

### Minimum / fallback
- Mirror `concentric(minimum:)`: `inner = max(minRadius, R − p − w)`. Pick `minRadius` for a stand-alone look so the element is never square unless intended.
- Use the fallback for components that are used both nested and stand-alone (WWDC25-356 above).

### When NOT to use concentric radii
1. **Padding ≥ radius** (`p + w ≥ R`): the formula gives 0, a square inner corner. Apple documents this outcome as acceptable ("the corner is square"). If it must look rounded, use `minimum:` and accept that the center is not shared **[doc + inferred]**.
2. **Capsules.** Capsule radius is half the height of the shape (WWDC25-356). The inner element in a capsule container is itself a capsule: `inner = (H − 2·(p + w)) / 2`, which equals `R − p − w` when `R = H/2`, so concentric and capsule give the same answer. This holds only if the inner height matches. Otherwise use a capsule for the child. Apple: "The capsule's geometry naturally supports concentricity." https://developer.apple.com/videos/play/wwdc2025/356/
3. **Dense desktop controls.** Apple keeps rounded rectangles for Mini/Small/Medium controls on macOS ("compact, high-density layouts like inspector panels") and uses capsules only for Large and X-Large (WWDC25-356 and WWDC25-323: https://developer.apple.com/videos/play/wwdc2025/323/). On desktop UI, don't force capsule or concentric everywhere.
4. **Near window edges on Mac/iPad.** Use a concentric shape aligned with the window edge. On phone layouts, use a capsule with extra margin instead (WWDC25-356). So the correct choice depends on the container.
5. **Fixed-radius corners that Apple itself uses**: the Notes sheet has fixed top corners and concentric bottom corners (ConcentricRectangle doc). Corners far from any container corner (and other corners where concentric would give 0) can stay fixed.
6. **Mixed content** (artwork, thumbnails, text fields inside one card): treat each child's corners individually. Corners that touch the card's corner get `R − inset`; edge-aligned content in the middle of the container gets 0 or a fixed radius. A single `p` is wrong when padding differs per side. Use `max(0, R − max(p_side1, p_side2))` for the corner between two sides **[inferred]** (the geometry is a circle offset by the nearest edge distance, which is exact only when the insets are equal).
7. **Asymmetric insets**: the exact concentric solution has an elliptical inner radius (R − p_x horizontal, R − p_y vertical). Apple's docs/talks say nothing about this. Practical answer is to use `R − min(p_x, p_y)` or `R − max(...)` **[inferred]**; when paddings differ a lot, pick the corner's nearest-inset value.

### Quick recipe
```
// QML/JS
function inner(R, p, w, minR = 0) { return Math.max(minR, R - p - w) }
// CSS
// outer: border-radius: R; border: w solid; padding: p
// child: border-radius: max(0px, calc(R - p))      /* browser already subtracted w for padding-box */
// child with explicit min: max(minR, calc(R - p))
```
- With smoothing (squircle): use the same ξ on both shapes and the same formula. Remember the corner footprint is `(1+ξ)·R` per edge, so for large R the inner corner may run out of straight-edge budget before the outer one.
- Fractional device pixels: round `R − p − w` after the subtraction, not before, so rounding doesn't accumulate.

## Gaps / not confirmable from primary sources
- Apple's exact clamping order (min vs max vs container radius) and its behavior with asymmetric insets: not documented.
- Whether Apple's continuous corners alter the `R − inset` math: not documented.
- Apple's pixel values for the iOS squircle: not published. Figma's ξ = 0.6 is an approximation.
- UIKit doc text was read from Apple's JSON doc endpoint (developer.apple.com/tutorials/data/...), which renders the same pages as the URLs cited.
- HIG pages `layout` and `windows` returned no concentric text. Only `toolbars` mentioned it.
