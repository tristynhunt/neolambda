import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs
import qs.components
import qs.services

// notification cards top right under the bar on the focused monitor
// click a card to open it or x to dismiss, critical ones stay until dismissed
PanelWindow {
    id: root

    visible: Notifs.popups.length > 0
    screen: Ui.focusedScreen()
    anchors {
        top: true
        right: true
    }
    margins {
        top: 6
        right: 12
    }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    implicitWidth: 380
    implicitHeight: column.implicitHeight + 8
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "neo-notifications"

    ColumnLayout {
        id: column

        width: 370
        spacing: 12

        Repeater {
            model: Notifs.popups

            BrutalBox {
                id: card

                required property var modelData
                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                readonly property var buttons: modelData.actions.filter(a => a.identifier !== "default")
                readonly property string icon: {
                    if (modelData.image)
                        return modelData.image;
                    const ic = modelData.appIcon;
                    if (!ic)
                        return "";
                    return ic.startsWith("/") || ic.startsWith("file:") ? ic : Quickshell.iconPath(ic, true);
                }

                Layout.preferredWidth: 360
                implicitHeight: content.implicitHeight + 24
                fill: critical ? Theme.salmon : Theme.paper
                pressed: area.pressed

                // expireTimeout can be in seconds or ms and 0 means up to us, so 6s
                Timer {
                    running: !card.critical && !area.containsMouse
                    interval: {
                        const t = card.modelData.expireTimeout;
                        return t <= 0 ? 6000 : (t > 100 ? t : t * 1000);
                    }
                    onTriggered: Notifs.hide(card.modelData)
                }

                MouseArea {
                    id: area

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifs.invoke(card.modelData)
                }

                RowLayout {
                    id: content

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 12
                    spacing: 12

                    // notification image or app icon, or the apps first letter on a lilac tile
                    Item {
                        Layout.alignment: Qt.AlignTop
                        implicitWidth: 36
                        implicitHeight: 36

                        Image {
                            anchors.fill: parent
                            visible: card.icon !== ""
                            source: card.icon
                            sourceSize.width: 72
                            sourceSize.height: 72
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }

                        Rectangle {
                            anchors.fill: parent
                            visible: card.icon === ""
                            radius: 8
                            color: Theme.accent
                            border.width: 1.5
                            border.color: Theme.ink

                            Text {
                                anchors.centerIn: parent
                                text: (card.modelData.appName || "?").charAt(0).toUpperCase()
                                color: Theme.ink
                                font.family: Theme.font
                                font.pixelSize: 15
                                font.weight: Font.Bold
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.appName || "notification"
                                color: card.critical ? Theme.ink : Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 11
                                font.italic: true
                                elide: Text.ElideRight
                            }

                            Glyph {
                                icon: ""
                                font.pixelSize: 12
                                onClicked: card.modelData.dismiss()
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: card.modelData.summary
                            color: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.weight: Font.Bold
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: card.modelData.body
                            textFormat: Text.StyledText
                            color: Theme.ink
                            font.family: Theme.font
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                        }

                        Flow {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            visible: card.buttons.length > 0
                            spacing: 8

                            Repeater {
                                model: card.buttons

                                BrutalBox {
                                    id: actionButton

                                    required property var modelData

                                    width: label.implicitWidth + 18
                                    height: 24
                                    radius: 6
                                    shadow: 2
                                    fill: Theme.cream
                                    pressed: actionArea.pressed

                                    Text {
                                        id: label
                                        anchors.centerIn: parent
                                        text: actionButton.modelData.text
                                        color: Theme.ink
                                        font.family: Theme.font
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                    }

                                    MouseArea {
                                        id: actionArea
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: actionButton.modelData.invoke()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
