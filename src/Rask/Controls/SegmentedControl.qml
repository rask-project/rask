pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T

// A segmented control as macOS 26 draws one (NSSegmentedControl, one
// choice): a glass capsule with a hairline edge, segments of equal width,
// the chosen one a lighter capsule inset in it that slides to the segment
// clicked (none while `currentIndex` is -1). `segments` are their titles;
// `icons`, if given, their symbols (by name: SF Symbols on macOS), and given
// less than its width it shows the icons alone, each title in a help tag.
// Its height and room follow its font: 13 px is the system's regular size.
T.Control {
    id: control

    property list<string> segments
    property list<string> icons
    // The app's to keep: bound to its state, changed on activated().
    property int currentIndex: 0
    readonly property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark
    readonly property bool hasIcons: icons.length > 0
    readonly property real iconSize: Math.round(font.pixelSize * 1.15)
    // The room on each side of a segment's title.
    readonly property real segmentPadding: Math.round(font.pixelSize * 1.1)
    // The widest title's (and its icon's), for each.
    readonly property real titledWidth: Math.ceil(Math.max(0, ...segments.map(title => metrics.advanceWidth(title)))) + (hasIcons ? iconSize + 6 : 0) + 2 * segmentPadding
    readonly property real iconWidth: iconSize + Math.round(font.pixelSize * 1.4)
    // Its width with the icons alone: given less than its titles need, it shows them so.
    readonly property real iconsWidth: iconWidth * segments.length + leftPadding + rightPadding
    readonly property bool compact: hasIcons && width < titledWidth * segments.length + leftPadding + rightPadding
    readonly property real segmentWidth: compact ? iconWidth : titledWidth

    // A segment clicked.
    signal activated(int index)

    implicitWidth: titledWidth * segments.length + leftPadding + rightPadding
    implicitHeight: Math.round(font.pixelSize * 2.3)
    padding: Math.max(2, Math.round(height * 0.14))
    font.pixelSize: 13
    Accessible.role: Accessible.PageTabList

    FontMetrics {
        id: metrics

        font: control.font
    }

    background: Rectangle {
        radius: height / 2
        border.width: 1
        border.color: control.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.09)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: control.dark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.75)
            }
            GradientStop {
                position: 1
                color: control.dark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(1, 1, 1, 0.55)
            }
        }
    }

    contentItem: Item {
        Rectangle {
            id: pill

            x: control.currentIndex * control.segmentWidth
            width: control.segmentWidth
            height: parent.height
            radius: height / 2
            visible: control.currentIndex >= 0 && control.currentIndex < control.segments.length
            color: control.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.08)

            Behavior on x {
                NumberAnimation {
                    duration: 180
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
                        opacity: segment.down ? 0.55 : (control.enabled ? 1 : 0.35)

                        Row {
                            anchors.centerIn: parent
                            spacing: 6

                            IconImage {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: control.hasIcons
                                name: control.icons[segment.index] ?? ""
                                sourceSize.width: control.iconSize
                                sourceSize.height: control.iconSize
                                color: control.dark ? "white" : Qt.rgba(0, 0, 0, 0.85)
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !control.compact
                                text: segment.text
                                font: segment.font
                                color: control.dark ? "white" : Qt.rgba(0, 0, 0, 0.85)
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
