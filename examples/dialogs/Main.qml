import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Rask.Dialogs
import Rask.Platform
import Rask.Updater

ApplicationWindow {
    id: root

    width: 520
    height: 360
    visible: true
    title: "Rask Dialogs"

    // English on purpose: Qt moves these into the macOS app menu by matching "About" and "Quit".
    menuBar: MenuBar {
        Menu {
            title: qsTr("Help")

            MenuItem {
                text: "About Rask Dialogs"
                onTriggered: aboutDialog.open()
            }
            MenuItem {
                text: "About Qt"
                onTriggered: aboutQtDialog.open()
            }
        }
    }

    AboutDialog {
        id: aboutDialog

        version: "Version " + Qt.application.version + " (example)"
    }

    AboutQtDialog {
        id: aboutQtDialog
    }

    Alert {
        id: saveAlert

        window: root
        style: Alert.Warning
        text: qsTr("Do you want to save the changes made to “Untitled”?")
        informativeText: qsTr("Your changes will be lost if you don’t save them.")
        buttons: [qsTr("Save"), qsTr("Don’t Save"), qsTr("Cancel")]
        onFinished: button => resultLabel.text = buttons[button]
    }

    Alert {
        id: modalAlert

        text: qsTr("An app-modal alert")
        informativeText: qsTr("Without a window it is not a sheet.")
        onFinished: button => resultLabel.text = qsTr("OK (%1)").arg(button)
    }

    TextPrompt {
        id: passwordPrompt

        window: root
        secure: true
        text: qsTr("Enter the password for “example.com”")
        informativeText: qsTr("A secure field: bullets, no copying.")
        placeholderText: qsTr("Password")
        onFinished: (button, value) => resultLabel.text = button === 0 ? qsTr("%1 characters").arg(value.length) : qsTr("Cancelled")
    }

    // The menu bar exists once the window is complete; Sparkle adds its item then.
    Component.onCompleted: Updater.start()

    // A fixed width, so the controls stay put when the result text changes.
    ColumnLayout {
        anchors.centerIn: parent
        width: 360
        spacing: 12

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.fillWidth: true
                text: qsTr("Appearance")
            }
            ComboBox {
                // Like an NSPopUpButton: no focus (and focus ring) from a click.
                focusPolicy: Qt.TabFocus
                model: [qsTr("System"), qsTr("Light"), qsTr("Dark")]
                currentIndex: Appearance.colorScheme
                onActivated: index => Appearance.colorScheme = index
            }
        }

        Button {
            Layout.fillWidth: true
            text: qsTr("About…")
            onClicked: aboutDialog.open()
        }
        Button {
            Layout.fillWidth: true
            text: qsTr("About Qt…")
            onClicked: aboutQtDialog.open()
        }
        Button {
            Layout.fillWidth: true
            text: qsTr("Save Changes? (sheet)")
            onClicked: saveAlert.open()
        }
        Button {
            Layout.fillWidth: true
            text: qsTr("App-modal Alert")
            onClicked: modalAlert.open()
        }
        Button {
            Layout.fillWidth: true
            text: qsTr("Password Prompt")
            onClicked: passwordPrompt.open()
        }
        Button {
            Layout.fillWidth: true
            enabled: Updater.available
            text: qsTr("Check for Updates…")
            onClicked: Updater.checkForUpdates()
        }
        Label {
            id: resultLabel

            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: Updater.available ? "" : qsTr("Updates are off: no SUFeedURL/SUPublicEDKey in Info.plist")
        }
    }
}
