# Decisions

## 2026-11-09 — Solid muted teal topbar panel borders

- Type: product
- Status: accepted
- Decision: Use Tychone's muted teal (`#56b6c2`) for shared topbar panel borders, retaining current 2px thickness and 45% opacity.
- Rules out: Inheriting the active window border gradient for panels, changing window borders, or changing panel layout and behavior.
- Approval: User confirmed "proceed" after the panel-only teal proposal.

## 2026-11-10 — Theme-aware bottom Island

- Type: product
- Status: superseded
- Decision: Bind Island's background to the active Omarchy theme and center its floating pill at the bottom, expanding panels upward. Keep hover reveal, media satellite, and resizing usable from the bottom edge.
- Rules out: A fixed black Island background, top-edge placement, or changes to the main bar layout.
- Approval: User confirmed "proceed" after the theme-inheritance and bottom-position proposal, including the plugin-update overwrite warning.

## 2026-11-10 — Concentric Island notification corners

- Type: product
- Status: superseded
- Decision: Derive nested notification icon-tile radii from their containing radius minus the actual padding, for both live notifications and notification history. Clamp to zero and half the tile size. Preserve outer radii and layout.
- Rules out: Independent percentage-based or fixed icon-tile radii unrelated to container padding.
- Approval: User requested the concentric-radius formula and confirmed both live notifications and notification history.

## 2026-11-10 — Derive notification boxes from original icon corners

- Type: product
- Status: superseded
- Decision: Preserve the original icon-tile radii (28% of tile height for live notifications, theme large radius for history). Derive notification-box radii as icon radius plus padding, including the folded history stack backing.
- Rules out: Changing icon curvature to fit existing outer notification corners. Supersedes the earlier outside-in interpretation.
- Approval: User clarified that the inner icon curvature should remain and determine the outer notification-box radius.

## 2026-11-10 — Match Island borders to shared control-center panels

- Type: product
- Status: superseded
- Decision: Give Island's pill (including live notifications) and history notification boxes the shared panel border: muted teal #56b6c2, 2px, 45% opacity. Keep the pill border visible at rest. Preserve notification radii and layout.
- Rules out: Hover-only pill borders, faint neutral notification edges, or changing the reference control-center styling.
- Approval: User requested the same border style as the control center for Island's pill and notifications to improve visibility.

## 2026-11-10 — Neutral glassy Island borders

- Type: product
- Status: superseded
- Decision: Use white at 45% opacity for Island and notification borders, retaining 2px width and existing curvature. Leave other control-center panels unchanged.
- Rules out: Teal or other colored Island border tints. Supersedes Island's previous teal-border decision.
- Approval: User rejected teal and requested gray or white.

## 2026-11-10 — Limit glassy borders to Island and popup notifications

- Type: product
- Status: accepted
- Decision: Keep 2px white borders at 45% opacity on Island's pill and popup notifications. Restore notification-center cards and folded stack backing to their original 1px center.edge borders. Preserve all current radii.
- Rules out: Glassy white borders on notification-history cards. Supersedes the broader neutral-border scope.
- Approval: User explicitly requested restoring notification-center card borders and limiting changes to the pill and popup notifications.

## 2026-11-10 — Try 22px popup notification corners

- Type: product
- Status: accepted
- Decision: Set live notification popup outer radius to 22px. Preserve original icon curvature, existing glassy border, and notification-center cards' concentric radii and original borders.
- Rules out: Deriving live popup outer radius from icon radius plus padding. Supersedes that portion of the earlier concentric-box decision; history-card sizing remains unchanged.
- Approval: User explicitly requested trying 22px popup corners.

## 2026-11-10 — Raise floating Island by 8px

- Type: product
- Status: superseded
- Decision: Increase floating Island's bottom gap from 8px to 16px. Keep edge reveal and optional reserved space aligned with the new position; preserve notch placement.
- Rules out: Keeping the floating pill at its original 8px bottom gap or changing its horizontal alignment.
- Approval: User requested moving Island up by about 8px.

## 2026-11-10 — Set Island bottom gap to 12px

- Type: product
- Status: superseded
- Decision: Set floating Island's bottom gap to 12px, including edge reveal and optional reserved space. Preserve notch placement.
- Rules out: The previous 16px floating bottom gap.
- Approval: User requested making the bottom gap 12px.

## 2026-11-10 — Separate Island from bottom window borders

- Type: product
- Status: superseded
- Decision: Set floating Island's bottom gap to 20px, keeping edge reveal and optional reserved space aligned. Preserve notch placement.
- Rules out: The previous 12px gap, which leaves little clearance above bottom window borders.
- Approval: User confirmed applying the proposed 20px bottom gap.

## 2026-11-10 — Preserve original expanded-panel borders

- Type: product
- Status: accepted
- Decision: Restore Island's expanded control center and other full panels to their original 1px theme raised-fill outline. Apply the 2px glassy-white outline only to the pill and popup notifications, including matching notch outlines.
- Rules out: Letting shared pill-outline styling override expanded-panel borders. Clarifies the earlier pill-and-popup-only scope.
- Approval: User explicitly requested fixing the unintended original control-center border change.

## 2026-11-10 — Match pill to original control-center border

- Type: product
- Status: accepted
- Decision: Use the control center's original 1px raised-fill border on the resting Island pill and other non-notification states. Keep the 2px glassy-white border only on popup notifications. Preserve positioning and radii.
- Rules out: A glassy-white border on the resting pill. Overrides the pill portion of the earlier glassy-border scope.
- Approval: User requested using the restored control-center border for the pill.

## 2026-11-10 — Fainter severity-tinted notification popup borders

- Type: product
- Status: superseded
- Decision: Use 30% opacity for popup borders: error/critical red, warning amber, normal theme accent, and low priority muted gray. Derive severity from notification urgency and standard error/warning icons, never message text. Keep pill, control-center and history borders unchanged, retaining popup border width and radius.
- Rules out: Fixed-white popup borders, 45% popup opacity, or classifying severity by notification title/body. Overrides the previous popup border color and opacity.
- Approval: User accepted the proposed mapping and opacity with "lets try that".

## 2026-11-10 — Opaque muted notification severity borders

- Type: product
- Status: superseded
- Decision: Render notification popup borders at full opacity using muted colors: error #a45c63, warning #a18450, low priority #737780, normal theme accent darkened by factor 1.5. Preserve severity classification, width, radii, and all non-popup borders.
- Rules out: Transparent severity borders or bright system-status colors. Supersedes the earlier 30%-opacity popup palette.
- Approval: User requested full opacity and delegated choosing solid colors that are not too bright.

## 2026-11-10 — Uniformly scale floating notification popups to 90%

- Type: product
- Status: superseded
- Decision: Render floating notification popups at 90% uniform scale, including contents, radii and border. Scale from bottom center to preserve the 20px bottom gap. Leave resting pill, expanded panels, history cards and notch-mode behavior unchanged.
- Rules out: Independently shrinking fonts or dimensions, distorted proportions, or changing popup bottom alignment.
- Approval: User accepted the proposed 90% scale with "lets try".

## 2026-11-10 — Try 85% popup scale with narrower width

- Type: product
- Status: superseded
- Decision: Render floating notification popups at 85% uniform scale and reduce their nominal width from 440px to 420px (357px rendered). Keep height, bottom alignment, severity borders and non-notification states unchanged.
- Rules out: The previous 90% scale and 440px popup width.
- Approval: User requested trying 85% scale with a slightly shorter width.

## 2026-11-10 — Narrow notification popups to 400px

- Type: product
- Status: accepted
- Decision: Reduce nominal notification popup width from 420px to 400px, retaining 85% scale (340px rendered). Preserve all other styling and positioning.
- Rules out: The previous 420px popup width.
- Approval: User requested a slightly shorter width again.

## 2026-11-10 — Warm purple normal-notification borders

- Type: product
- Status: accepted
- Decision: Replace the normal popup's darkened theme-accent border with muted warm purple #92729e at full opacity. Retain error #a45c63, warning #a18450 and low-priority #737780, plus current sizing and non-popup borders.
- Rules out: Theme-accent/teal borders for normal notification popups. Supersedes the previous normal-notification palette choice only.
- Approval: User requested replacing notification teal borders with warm purple.

## 2026-11-11 — Top-right Island and animation origin

- Type: product
- Status: superseded
- Decision: Anchor Island at the top right with the existing 20px floating clearance and animate from Item.TopRight. Expand panels downward and leftward. Align edge reveal, reserved space, notch geometry, media satellite, tooltips and resize grip with top-edge placement. Keep hover capsules on the available left side. Preserve theme and notification styling.
- Rules out: Bottom-center placement, upward panel expansion and bottom-centered scaling. Supersedes prior placement decisions only. Later superseded by bottom-center placement.
- Approval: User requested moving Island to the top right with a top-right animation origin.

## 2026-11-11 — Right-edge Island animation origin

- Type: product
- Status: superseded
- Decision: Keep Island anchored at the top right, but animate scale and size morphs from the vertical center of its right edge. Preserve top-right placement, downward expansion, and existing styling.
- Rules out: Top-right animation origin. Supersedes only the origin portion of the top-right placement decision. Later superseded by bottom-center placement.
- Approval: User requested changing the animation origin to the right.

## 2026-11-11 — Equal notification top and right gaps

- Type: product
- Status: accepted
- Decision: Compensate floating notification positioning for right-centered scaling so its visible top and right clearances both remain 20px. Preserve the right-edge animation origin and all other states.
- Rules out: Extra top clearance caused by scaling around the vertical center. Overrides prior notification vertical positioning only.
- Approval: User requested moving notifications slightly upward to equalize top and right spacing.

## 2026-11-20 — Keep Island customizations through upstream updates

- Type: construction
- Status: accepted
- Decision: Keep Island UI customizations on branch `local`. Let upstream's `services/update.sh` fast-forward `main` only. Rebase `local` onto that `main` afterward, preserving upstream's update-failure banner and full notification text. On conflict, abort and leave the previous `local` checked out.
- Rules out: Carrying the customization as an uncommitted diff, committing it on `main`, or replacing upstream's updater with a second update implementation.
- Approval: User said "proceed with what is not done" after the rebase-update plan, then reported the resulting update failure.

## 2026-11-11 — Right-edge Island entrance and exit

- Type: product
- Status: superseded
- Decision: Keep Item.Right as the scaling origin and animate Island hiding and revealing horizontally through the right edge. Preserve visible top/right spacing and notch positioning.
- Rules out: Sliding upward through the top edge. Supersedes the top-edge hide/reveal motion only. Later superseded by bottom-center placement.
- Approval: User requested the animation origin and exit direction be right, not top.

## 2026-07-13 — Bottom-center Island

- Type: product
- Status: superseded
- Decision: Center the floating Island horizontally at the bottom, with the existing 20px clearance. Scale from the bottom center and hide downward. Keep the right-aligned hover reveal strip and reserved bottom space.
- Rules out: Top-right placement, right-edge scaling, and horizontal hide motion. Supersedes the top-right placement and right-edge animation decisions.
- Approval: User requested centering the Island.

## 2026-11-24 — Island docked in a top bar

- Type: product
- Status: accepted
- Decision: Island is the only bar. It runs in notch mode at top-center, flush with an opaque bar strip (`dockedBar`), with no border or shadow at rest. Workspaces sit at the left edge as kanji numerals (`workspaceKanji`); wifi, volume and battery sit at the right edge. Tray, notification, Bluetooth and Omarchy-bar items are off. The strip reserves space (`reserveSpace`), Island is pinned to `eDP-1` (`bar.output`), and it hides only with the bar. Notification popups keep their size, corners and glassy border.
- Rules out: Bottom or top-right floating placement, horizontal hide/reveal, running a second Omarchy bar, hosting the workspaces plugin as a bar widget. Supersedes bottom-center Island placement.
- Approval: User asked to merge Island and topbar and confirmed each branch of the design in the grilling session.
