pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import QtQuick.Controls.impl

import Rask.Platform

// A flat button of a bar (a split's bar, a formatting bar, a sidebar's
// header), as Xcode's and Qt Creator's: an icon (`icon.name`, an SF Symbol)
// and a light fill under the pointer; checked, the icon in the accent color.
// ToolbarButton is the title bar's, in a ToolbarGroup's glass capsule.
T.ToolButton {
    id: button

    // Shown in a HelpTag when the pointer rests on the button.
    property string toolTip
    // Not `enabled`: IconImage draws the symbol once, in the state the
    // button had then, so the button stays enabled and this only fades it.
    property bool available: true

    implicitWidth: 28
    implicitHeight: 26
    padding: 0
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    icon.width: 15
    icon.height: 15

    background: Rectangle {
        radius: 6
        color: button.hovered && button.available ? Qt.alpha(SystemColors.label, button.down ? 0.16 : 0.08) : "transparent"
    }

    HelpTag {
        text: button.toolTip
    }

    contentItem: IconImage {
        name: button.icon.name
        source: button.icon.source
        sourceSize.width: button.icon.width
        sourceSize.height: button.icon.height
        fillMode: Image.Pad
        color: button.checked ? SystemColors.controlAccent : SystemColors.label
        opacity: !button.available ? 0.35 : (button.hovered || button.checked ? 1 : 0.8)
    }
}
