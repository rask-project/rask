pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.impl
import QtQuick.Effects
import QtQuick.Templates as T

// A segmented control as macOS draws one (NSSegmentedControl, one choice):
// a capsule of segments of equal width, the chosen one a raised pill that
// slides to the segment clicked (none while `currentIndex` is -1).
// `segments` are their titles; `icons`, if given, their symbols (by name:
// SF Symbols on macOS), and given less than its width it shows the icons
// alone, each title in a help tag.
T.Control {
    id: control

    property list<string> segments
    property list<string> icons
    // The app's to keep: bound to its state, changed on activated().
    property int currentIndex: 0
    readonly property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark
    readonly property bool hasIcons: icons.length > 0
    // The widest title's (and its icon's), for each.
    readonly property real titledWidth: Math.ceil(Math.max(0, ...segments.map(title => metrics.advanceWidth(title)))) + (hasIcons ? iconSize + 5 : 0) + 24
    readonly property real iconSize: Math.round(font.pixelSize * 1.1)
    // Narrower than its titles: icons alone.
    readonly property bool compact: hasIcons && width < titledWidth * segments.length + leftPadding + rightPadding
    readonly property real segmentWidth: compact ? iconSize + 18 : titledWidth

    // A segment clicked.
    signal activated(int index)

    implicitWidth: titledWidth * segments.length + leftPadding + rightPadding
    implicitHeight: 24
    padding: 2
    font.pixelSize: 13
    Accessible.role: Accessible.PageTabList

    FontMetrics {
        id: metrics

        font: control.font
    }

    background: Rectangle {
        radius: height / 2
        color: control.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)
    }

    contentItem: Item {
        RectangularShadow {
            anchors.fill: pill
            radius: pill.radius
            blur: 3
            offset.y: 0.5
            color: Qt.rgba(0, 0, 0, control.dark ? 0.3 : 0.18)
            visible: pill.visible
        }

        Rectangle {
            id: pill

            x: control.currentIndex * control.segmentWidth
            width: control.segmentWidth
            height: parent.height
            radius: height / 2
            visible: control.currentIndex >= 0 && control.currentIndex < control.segments.length
            color: control.dark ? Qt.rgba(1, 1, 1, 0.24) : "white"

            Behavior on x {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }

        Row {
            anchors.fill: parent

            Repeater {
                model: control.segments

                T.AbstractButton {
                    id: segment

                    required property int index
                    required property string modelData

                    width: control.segmentWidth
                    height: parent.height
                    focusPolicy: Qt.NoFocus
                    text: modelData
                    font: control.font
                    checkable: true
                    checked: index === control.currentIndex
                    Accessible.role: Accessible.PageTab
                    Accessible.name: text

                    contentItem: Item {
                        opacity: segment.down ? 0.6 : (control.enabled ? 0.85 : 0.35)

                        Row {
                            anchors.centerIn: parent
                            spacing: 5

                            IconImage {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: control.hasIcons
                                name: control.icons[segment.index] ?? ""
                                sourceSize.width: control.iconSize
                                sourceSize.height: control.iconSize
                                color: control.dark ? "white" : "black"
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !control.compact
                                text: segment.text
                                font: segment.font
                                color: control.dark ? "white" : "black"
                            }
                        }
                    }

                    // Icons alone: the title when the pointer rests.
                    HelpTag {
                        text: control.compact ? segment.text : ""
                    }

                    onClicked: control.activated(index)
                }
            }
        }
    }
}
