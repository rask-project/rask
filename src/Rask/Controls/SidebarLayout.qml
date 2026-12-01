pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Rask.Window

// The layout of macOS System Settings for a window whose content extends under
// the title bar (a NativeWindow): a full-height sidebar under the window
// buttons, transparent so the window's blur shows through, and an opaque
// content pane with the current section's title next to the buttons and its
// page below. Pages are the children, one per section, in order.
//
//   SidebarLayout {
//       anchors.fill: parent
//       titleBarHeight: window.SafeArea.margins.top
//       sections: [{ title: qsTr("General"), iconSource: Qt.resolvedUrl("icons/general.svg") }]
//       ColumnLayout { FormGroup { FormRow { … } } }
//   }
//
// A page taller than the content pane scrolls. With `navigation`, as System
// Settings: back and forward in a glass capsule before the title (⌘[ and ⌘]),
// through the sections and sub-pages visited; a page opens a sub-page of its
// own with open(), whose title replaces the section's (the window's
// NativeWindow's `unifiedToolbar` gives the taller title bar it fits).
Item {
    id: layout

    // [{ title, iconName or iconSource, badge (optional) }]. The icons are the
    // app's: a theme icon name, or an image URL (Qt.resolvedUrl() it where the
    // array is written, since it is resolved here otherwise).
    property var sections: []
    property int currentIndex: 0
    property real sidebarWidth: 210
    // Height of the title bar the content extends under: the window's
    // SafeArea.margins.top.
    property real titleBarHeight: 28
    property color contentColor: systemPalette.window
    // Back and forward before the title; the window's NativeWindow stays put
    // under them.
    property bool navigation: false
    property NativeWindow nativeWindow: null
    // The current section's sub-page (a page tells its own apart by it) and
    // its title; empty: the section's page itself.
    readonly property string subpage: layout.place.subpage
    readonly property string subpageTitle: layout.place.title
    readonly property bool canGoBack: layout.historyIndex > 0
    readonly property bool canGoForward: layout.historyIndex + 1 < layout.history.length
    default property alias pages: stack.data

    readonly property string sectionTitle: layout.sections.length > layout.currentIndex ? layout.sections[layout.currentIndex].title : ""
    readonly property string currentTitle: layout.subpageTitle !== "" ? layout.subpageTitle : layout.sectionTitle
    // The places visited: {index, subpage, title}; the first once complete.
    property var history: []
    property int historyIndex: -1
    readonly property var place: layout.historyIndex >= 0 ? layout.history[layout.historyIndex] : {
        index: layout.currentIndex,
        subpage: "",
        title: ""
    }

    // Shows the current section's sub-page `subpage`, titled `title`.
    function open(subpage: string, title: string) {
        layout.visit(layout.currentIndex, subpage, title);
    }

    function back() {
        if (layout.canGoBack)
            layout.historyIndex -= 1;
    }

    function forward() {
        if (layout.canGoForward)
            layout.historyIndex += 1;
    }

    // The current place, read now (`place` may not have followed yet in a handler).
    function here(): var {
        return layout.historyIndex >= 0 ? layout.history[layout.historyIndex] : layout.place;
    }

    function visit(index: int, subpage: string, title: string) {
        const here = layout.here();
        if (layout.historyIndex < 0 || (here.index === index && here.subpage === subpage))
            return;
        const kept = layout.history.slice(Math.max(0, layout.historyIndex - 48), layout.historyIndex + 1);
        kept.push({
            index: index,
            subpage: subpage,
            title: title
        });
        layout.history = kept;
        layout.historyIndex = kept.length - 1;
    }

    Component.onCompleted: {
        layout.history = [
            {
                index: layout.currentIndex,
                subpage: "",
                title: ""
            }
        ];
        layout.historyIndex = 0;
    }
    onHistoryIndexChanged: layout.currentIndex = layout.here().index
    onSubpageChanged: scroller.contentY = 0
    // Set from outside (the app choosing a section): a visit too.
    onCurrentIndexChanged: {
        if (layout.here().index !== layout.currentIndex)
            layout.visit(layout.currentIndex, "", "");
    }

    Shortcut {
        enabled: layout.navigation
        sequence: "Ctrl+["
        onActivated: layout.back()
    }
    Shortcut {
        enabled: layout.navigation
        sequence: "Ctrl+]"
        onActivated: layout.forward()
    }
    readonly property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark
    readonly property color separatorColor: dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.1)

    SystemPalette {
        id: systemPalette

        colorGroup: SystemPalette.Active
    }

    // Opaque content pane right of the sidebar, separated by a hairline.
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: parent.width - layout.sidebarWidth

        color: layout.contentColor

        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1

            color: layout.separatorColor
        }
    }

    RowLayout {
        anchors.fill: parent

        spacing: 0

        // Sidebar: edge to edge, transparent so the window blur shows through.
        ColumnLayout {
            // Its rows fill width, which would make the column stretch too;
            // pin it so it ends exactly at the content pane's hairline.
            Layout.fillWidth: false
            Layout.minimumWidth: layout.sidebarWidth - 20
            Layout.maximumWidth: layout.sidebarWidth - 20
            Layout.fillHeight: true
            Layout.topMargin: layout.titleBarHeight + 6
            Layout.leftMargin: 10
            Layout.rightMargin: 10

            spacing: 2

            Repeater {
                model: layout.sections

                delegate: SidebarItem {
                    required property int index
                    required property var modelData

                    title: modelData.title
                    iconName: modelData.iconName ?? ""
                    iconSource: modelData.iconSource ?? ""
                    badge: modelData.badge ?? ""
                    selected: layout.currentIndex === index
                    onClicked: layout.visit(index, "", "")
                }
            }

            Item {
                Layout.fillHeight: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            spacing: 0

            // Back and forward, then the title, vertically centered with
            // the window buttons.
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: layout.titleBarHeight
                Layout.leftMargin: layout.navigation ? 12 : 24
                Layout.rightMargin: 24
                Layout.bottomMargin: layout.navigation ? 8 : 16

                spacing: 12

                // Over the opaque content pane: its glass drawn.
                ToolbarGroup {
                    visible: layout.navigation
                    nativeWindow: layout.nativeWindow
                    drawn: true

                    ToolbarButton {
                        icon.name: "chevron.backward"
                        toolTip: qsTr("Back")
                        enabled: layout.canGoBack
                        onClicked: layout.back()
                    }
                    ToolbarButton {
                        icon.name: "chevron.forward"
                        toolTip: qsTr("Forward")
                        enabled: layout.canGoForward
                        onClicked: layout.forward()
                    }
                }

                Label {
                    Layout.fillWidth: true

                    text: layout.currentTitle
                    font.pointSize: 15
                    font.weight: Font.Bold
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }

            Flickable {
                id: scroller

                readonly property Item page: stack.children[stack.currentIndex] ?? null

                Layout.fillWidth: true
                Layout.fillHeight: true

                clip: true
                contentWidth: width
                // The page's bottom margin scrolls with it.
                contentHeight: stack.height + 24
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: OverlayScrollBar {}

                StackLayout {
                    id: stack

                    x: 24
                    width: scroller.width - 48
                    height: Math.max(scroller.height - 24, scroller.page?.implicitHeight ?? 0)

                    currentIndex: layout.currentIndex
                    onCurrentIndexChanged: scroller.contentY = 0
                }
            }
        }
    }
}
