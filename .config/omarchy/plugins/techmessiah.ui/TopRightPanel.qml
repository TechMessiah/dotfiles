import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Ui

// Shared bar-widget panel for the techmessiah.* widgets (and OmaPets): a local
// variant of qs.Ui's KeyboardPanel with the same layer-shell scaffolding,
// focus-priming, and outside-click dismissal, docked against the bar at its
// triggering icon (or centered on screen with centerOnScreen), over a dimmed
// backdrop. It registers with the bar as its own popout rather than as the
// widget, so the bar draws no open-panel mark under the icon.
PanelWindow {
  id: trpRoot

  required property Item anchorItem
  required property QtObject bar
  property var owner: null
  property int margin: Style.gapsOut
  property int padding: Style.spacing.popupPadding
  property int contentWidth: Style.space(280)
  property int contentHeight: Style.space(200)
  // Tychone's muted teal, independent of the active window border gradient.
  property color activeBorderColor: "#56b6c2"
  // Translucent and thinner than a window border so it reads as a glassy edge.
  property var borderSpec: Border.flat(Util.alpha(activeBorderColor, 0.45), 2)
  property bool centerOnScreen: false
  property bool open: false
  property int gap: Style.gapsOut
  // Extra distance between the bar's bottom edge and the card when the bar is
  // on top. Lets individual panels sit slightly below the bar.
  property int topOffset: 0
  property bool popoutSwitching: false
  property bool popoutSwitchClosing: false
  property bool focusPrimed: false
  property Item focusTarget: null

  default property alias contentItem: trpContentHolder.children

  readonly property var coordinatorKey: trpRoot

  // The bar calls this on the active popout when another panel opens.
  function closeForPopoutSwitch() {
    if (owner && "closeForPopoutSwitch" in owner) owner.closeForPopoutSwitch()
    else close()
  }
  readonly property var anchorWindow: anchorItem ? anchorItem.QsWindow.window : null
  readonly property string barPos: bar ? bar.position : "top"

  function close() {
    if (owner && "close" in owner) owner.close()
    else trpRoot.open = false
  }

  function beginFocusPrime() {
    if (open && backingWindowVisible) focusPrimeTimer.restart()
  }

  screen: anchorWindow ? anchorWindow.screen : null
  visible: open || card.opacity > 0 || popoutSwitching
  color: "transparent"
  exclusionMode: ExclusionMode.Ignore

  WlrLayershell.namespace: "omarchy-keyboard-panel"
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: open
    ? (focusPrimed ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.Exclusive)
    : WlrKeyboardFocus.None

  onBackingWindowVisibleChanged: beginFocusPrime()

  anchors {
    top: true
    bottom: true
    left: true
    right: true
  }

  readonly property real barThickness: !bar ? 0
    : (typeof bar.barSizeFor === "function" && screen ? bar.barSizeFor(screen.name) : bar.barSize)
  readonly property real _barStripSize: barThickness + gap
  mask: Region {
    width: trpRoot.screenW
    height: trpRoot.screenH
  }

  TransformWatcher {
    id: trpAnchorWatcher
    a: anchorWindow ? anchorWindow.contentItem : null
    b: anchorItem
  }

  readonly property point anchorScreenPos: {
    trpAnchorWatcher.transform
    if (!anchorItem || !anchorWindow) return Qt.point(0, 0)
    return anchorItem.mapToItem(anchorWindow.contentItem, 0, 0)
  }
  readonly property real anchorW: anchorItem ? anchorItem.width : 0
  readonly property real anchorH: anchorItem ? anchorItem.height : 0
  readonly property real screenW: screen ? screen.width : 0
  readonly property real screenH: screen ? screen.height : 0
  // Capped so a tall or wide card stops at the same gaps_out inset as tiled
  // windows instead of running into the bar or the opposite screen edge.
  readonly property real availableCardWidth: screenW > 0
    ? Math.max(120, screenW - windowGap * 2 - ((barPos === "left" || barPos === "right") ? barThickness : 0))
    : 0
  readonly property real availableCardHeight: screenH > 0
    ? Math.max(120, screenH - windowGap * 2 - ((barPos === "top" || barPos === "bottom") ? barThickness : 0))
    : 0
  readonly property real verticalContentInset: padding * 2 + Border.top(borderSpec) + Border.bottom(borderSpec)

  function fittedContentWidth(width, cap) {
    var desired = Math.max(1, Number(width) || 1)
    var maxWidth = trpRoot.availableCardWidth > 0 ? trpRoot.availableCardWidth : desired
    if (cap !== undefined && Number(cap) > 0) maxWidth = Math.min(maxWidth, Number(cap))
    return Math.round(Math.min(desired, maxWidth))
  }

  function fittedContentHeight(implicitHeight, cap) {
    var desired = Math.max(trpRoot.verticalContentInset, (Number(implicitHeight) || 0) + trpRoot.verticalContentInset)
    var maxHeight = trpRoot.availableCardHeight > 0 ? trpRoot.availableCardHeight : desired
    if (cap !== undefined && Number(cap) > 0) maxHeight = Math.min(maxHeight, Number(cap))
    return Math.round(Math.min(desired, maxHeight))
  }

  function cappedContentHeight(height) {
    var desired = Math.max(trpRoot.padding * 2, Number(height) || trpRoot.padding * 2)
    var maxHeight = trpRoot.availableCardHeight > 0 ? trpRoot.availableCardHeight : desired
    return Math.round(Math.min(desired, maxHeight))
  }

  readonly property real barW: anchorWindow ? anchorWindow.width : screenW
  readonly property real barH: anchorWindow ? anchorWindow.height : 0
  // Hyprland's own gaps_out, which is what insets tiled windows from the
  // screen edge. Style.gapsOut is that value halved (Commons/Style.qml
  // applyGapsOutJson), so a card laid out on `margin` alone overhangs the
  // window borders it is meant to line up with by half a gap.
  readonly property int windowGap: Style.gapsOut * 2

  // Centered on the triggering icon along the bar and docked against it,
  // windowGap (Hyprland's gaps_out) away so the card lines up with the tiled
  // windows' borders.
  readonly property point cardOrigin: {
    if (!bar || centerOnScreen) return Qt.point(Math.round((screenW - contentWidth) / 2), Math.round((screenH - contentHeight) / 2))
    var x = anchorScreenPos.x + anchorW / 2 - contentWidth / 2
    var y = anchorScreenPos.y + anchorH / 2 - contentHeight / 2
    if (barPos === "bottom") y = screenH - barThickness - windowGap - contentHeight
    else if (barPos === "left") x = barThickness + windowGap
    else if (barPos === "right") x = screenW - barThickness - windowGap - contentWidth
    else y = barThickness + windowGap + topOffset
    x = Math.max(windowGap, Math.min(x, screenW - contentWidth - windowGap))
    y = Math.max(windowGap, Math.min(y, screenH - contentHeight - windowGap))
    return Qt.point(Math.round(x), Math.round(y))
  }

  readonly property string panelBorderScript: String(Qt.resolvedUrl("panel-border")).replace(/^file:\/\//, "")

  onOpenChanged: {
    if (open) {
      Quickshell.execDetached([panelBorderScript, "dim"])
    } else {
      // Switching straight to another panel closes this one first; leave the
      // window dimmed for the incoming panel instead of flashing it back.
      Qt.callLater(function() {
        if (!trpRoot.open && !(trpRoot.bar && trpRoot.bar.activePopout))
          Quickshell.execDetached([trpRoot.panelBorderScript, "restore"])
      })
    }
    if (open) {
      focusPrimed = false
      beginFocusPrime()
      if (focusTarget) Qt.callLater(function() {
        if (trpRoot.open && trpRoot.focusTarget) trpRoot.focusTarget.forceActiveFocus()
      })
    } else {
      focusPrimeTimer.stop()
      focusPrimed = false
    }
    if (!bar) return
    if (open) {
      popoutSwitchClosing = false
      popoutSwitching = bar.activePopout && bar.activePopout !== coordinatorKey
      bar.requestPopout(coordinatorKey)
      if (popoutSwitching) popoutSwitchTimer.restart()
    } else {
      popoutSwitchClosing = !!(owner && owner.popoutSwitchClosing)
      popoutSwitching = false
      if (bar.activePopout === coordinatorKey) bar.releasePopout(coordinatorKey)
      if (popoutSwitchClosing) closeSwitchTimer.restart()
    }
  }

  Timer {
    id: focusPrimeTimer
    interval: 75
    onTriggered: if (trpRoot.open) trpRoot.focusPrimed = true
  }

  Timer {
    id: popoutSwitchTimer
    interval: 150
    onTriggered: trpRoot.popoutSwitching = false
  }

  Timer {
    id: closeSwitchTimer
    interval: 1
    onTriggered: trpRoot.popoutSwitchClosing = false
  }

  // Dims everything but the bar, fading with the card.
  Rectangle {
    readonly property real barStrip: trpRoot.barThickness
    anchors.fill: parent
    anchors.topMargin: trpRoot.barPos === "top" ? barStrip : 0
    anchors.bottomMargin: trpRoot.barPos === "bottom" ? barStrip : 0
    anchors.leftMargin: trpRoot.barPos === "left" ? barStrip : 0
    anchors.rightMargin: trpRoot.barPos === "right" ? barStrip : 0
    // Black rather than the theme's menu scrim: that tints toward the theme
    // background, which barely registers over dark windows.
    color: Qt.rgba(0, 0, 0, 0.45)
    opacity: card.opacity
  }

  MouseArea {
    id: trpDismissArea
    anchors.fill: parent
    enabled: trpRoot.open
    acceptedButtons: Qt.AllButtons
    hoverEnabled: true
    property bool hoveringBar: false
    cursorShape: hoveringBar ? Qt.PointingHandCursor : Qt.ArrowCursor

    function inBarRegion(px, py) {
      if (trpRoot.barPos === "bottom") return py >= trpRoot.screenH - trpRoot._barStripSize
      if (trpRoot.barPos === "left") return px <= trpRoot._barStripSize
      if (trpRoot.barPos === "right") return px >= trpRoot.screenW - trpRoot._barStripSize
      return py <= trpRoot._barStripSize
    }

    function barPoint(px, py) {
      if (trpRoot.barPos === "bottom") return Qt.point(px, py - (trpRoot.screenH - trpRoot.barH))
      if (trpRoot.barPos === "right") return Qt.point(px - (trpRoot.screenW - trpRoot.barW), py)
      return Qt.point(px, py)
    }

    function pressTargetAt(px, py) {
      if (!trpRoot.anchorWindow || !trpRoot.anchorWindow.contentItem || !trpRoot.bar || !trpRoot.bar.clickTargets) return null
      var p = barPoint(px, py)
      var targets = trpRoot.bar.clickTargets
      for (var i = targets.length - 1; i >= 0; i--) {
        var target = targets[i]
        if (!target || !target.triggerPress || target.visible === false || target.opacity === 0 || !target.mapToItem) continue
        if (trpRoot.bar.targetBelongsToWindow && !trpRoot.bar.targetBelongsToWindow(target, trpRoot.anchorWindow)) continue
        var pos = trpRoot.anchorWindow.itemPosition(target)
        if (p.x >= pos.x && p.x <= pos.x + target.width && p.y >= pos.y && p.y <= pos.y + target.height) return target
      }
      return null
    }

    function forwardBarClick(px, py, button) {
      if (button !== Qt.LeftButton && button !== Qt.RightButton && button !== Qt.MiddleButton) return false
      var target = pressTargetAt(px, py)
      if (!target) return false
      target.triggerPress(button)
      return true
    }

    onPositionChanged: function(mouse) { hoveringBar = inBarRegion(mouse.x, mouse.y) }
    onExited: hoveringBar = false
    onClicked: function(mouse) {
      if (trpRoot.focusPrimed && inBarRegion(mouse.x, mouse.y) && forwardBarClick(mouse.x, mouse.y, mouse.button)) return
      trpRoot.close()
    }
  }

  Variants {
    model: trpRoot.open ? Quickshell.screens : []

    delegate: Component {
      PanelWindow {
        required property var modelData

        screen: modelData
        visible: trpRoot.open && !!trpRoot.screen && modelData.name !== trpRoot.screen.name
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.namespace: "omarchy-keyboard-panel-dismiss"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        anchors {
          top: true
          bottom: true
          left: true
          right: true
        }

        MouseArea {
          anchors.fill: parent
          acceptedButtons: Qt.AllButtons
          onPressed: trpRoot.close()
        }
      }
    }
  }

  BorderSurface {
    id: card
    x: trpRoot.cardOrigin.x
    y: trpRoot.cardOrigin.y
    width: trpRoot.contentWidth
    height: trpRoot.contentHeight
    color: Color.popups.background
    borderSpec: trpRoot.borderSpec
    padding: trpRoot.padding
    radius: Style.cornerRadius
    opacity: trpRoot.open || trpRoot.popoutSwitching ? 1.0 : 0

    Behavior on opacity {
      enabled: !trpRoot.popoutSwitching && !trpRoot.popoutSwitchClosing
      NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
    }

    MouseArea {
      anchors.fill: parent
      acceptedButtons: Qt.AllButtons
    }

    Item {
      id: trpContentHolder
      anchors.fill: parent
      anchors.topMargin: card.contentTopInset
      anchors.rightMargin: card.contentRightInset
      anchors.bottomMargin: card.contentBottomInset
      anchors.leftMargin: card.contentLeftInset
      opacity: trpRoot.popoutSwitching ? (trpRoot.open ? 1.0 : 0) : 1.0

      Behavior on opacity {
        enabled: trpRoot.popoutSwitching
        NumberAnimation { duration: 140; easing.type: Easing.OutCubic }
      }
    }
  }
}
