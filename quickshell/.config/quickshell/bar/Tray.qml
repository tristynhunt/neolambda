import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs
import qs.components

// apps running in the background like discord after you close it, spotify, steam etc
// left click opens the app, right click shows its own menu (quit is usually there)
// middle click runs its secondary action, click outside the menu to close it
BrutalBox {
    id: root

    required property var barWindow
    property var menuItem: null   // tray item whose menu is open
    property var menuStack: []    // open submenus, innermost last

    function openMenu(item: var, icon: Item): void {
        menuItem = item;
        menuStack = [];
        popup.anchor.item = icon;
        popup.visible = true;
    }

    visible: SystemTray.items.values.length > 0
    implicitWidth: icons.implicitWidth + 20
    implicitHeight: 28
    radius: 8
    shadow: 2
    fill: Theme.paper

    RowLayout {
        id: icons

        anchors.centerIn: parent
        spacing: 10

        Repeater {
            model: SystemTray.items.values

            Item {
                id: entry

                required property var modelData

                implicitWidth: 16
                implicitHeight: 16

                IconImage {
                    anchors.fill: parent
                    source: entry.modelData.icon
                    asynchronous: true
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        const item = entry.modelData;
                        if (mouse.button === Qt.RightButton || (mouse.button === Qt.LeftButton && item.onlyMenu))
                            root.openMenu(item, entry);
                        else if (mouse.button === Qt.MiddleButton)
                            item.secondaryActivate();
                        else
                            item.activate();
                    }
                    onWheel: wheel => entry.modelData.scroll(wheel.angleDelta.y, false)
                }
            }
        }
    }

    QsMenuOpener {
        id: opener
        menu: root.menuStack.length > 0 ? root.menuStack[root.menuStack.length - 1] : (root.menuItem?.menu ?? null)
    }

    PopupWindow {
        id: popup

        // hangs below the icon and grows left so it stays on screen
        anchor.window: root.barWindow
        anchor.rect.width: anchor.item ? anchor.item.width : 0
        anchor.rect.height: anchor.item ? anchor.item.height + 14 : 0
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left
        grabFocus: true
        visible: false
        color: "transparent"
        implicitWidth: 240 + Theme.shadow
        implicitHeight: menu.implicitHeight + 24 + Theme.shadow
        onVisibleChanged: {
            if (!visible) {
                root.menuItem = null;
                root.menuStack = [];
            }
        }

        BrutalBox {
            width: parent.width - Theme.shadow
            height: parent.height - Theme.shadow
            fill: Theme.paper

            ColumnLayout {
                id: menu

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 4
                    spacing: 8

                    Glyph {
                        visible: root.menuStack.length > 0
                        icon: ""
                        font.pixelSize: 11
                        onClicked: root.menuStack = root.menuStack.slice(0, -1)
                    }

                    Caption {
                        Layout.fillWidth: true
                        text: root.menuItem ? (root.menuItem.tooltipTitle || root.menuItem.title || root.menuItem.id) : ""
                        color: Theme.ink
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 2
                    color: Theme.ink
                    opacity: 0.2
                }

                Repeater {
                    model: opener.children?.values ?? []

                    Item {
                        id: row

                        required property var modelData
                        readonly property bool separator: modelData.isSeparator

                        Layout.fillWidth: true
                        implicitHeight: separator ? 10 : 30

                        Rectangle {
                            visible: row.separator
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 1.5
                            color: Theme.ink
                            opacity: 0.15
                        }

                        Rectangle {
                            anchors.fill: parent
                            visible: !row.separator && area.containsMouse && row.modelData.enabled
                            radius: 6
                            color: Theme.accent
                            border.width: 1.5
                            border.color: Theme.ink
                        }

                        RowLayout {
                            visible: !row.separator
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            IconImage {
                                visible: (row.modelData.icon ?? "") !== ""
                                implicitSize: 14
                                source: row.modelData.icon ?? ""
                            }

                            Text {
                                Layout.fillWidth: true
                                // dbus menus mark keyboard accelerators with _
                                text: (row.modelData.text ?? "").replace(/_([^_])/g, "$1")
                                color: row.modelData.enabled ? Theme.ink : Theme.muted
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                            }

                            Glyph {
                                visible: row.modelData.checkState === Qt.Checked
                                icon: ""
                                interactive: false
                                font.pixelSize: 10
                            }

                            Glyph {
                                visible: row.modelData.hasChildren
                                icon: ""
                                interactive: false
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: area

                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: !row.separator && row.modelData.enabled
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (row.modelData.hasChildren) {
                                    root.menuStack = root.menuStack.concat([row.modelData]);
                                } else {
                                    row.modelData.triggered();
                                    popup.visible = false;
                                }
                            }
                        }
                    }
                }

                // apps without a menu still get a way back to their window
                Item {
                    visible: root.menuItem !== null && !root.menuItem.hasMenu
                    Layout.fillWidth: true
                    implicitHeight: 30

                    Rectangle {
                        anchors.fill: parent
                        visible: openArea.containsMouse
                        radius: 6
                        color: Theme.accent
                        border.width: 1.5
                        border.color: Theme.ink
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        text: "Open"
                        color: Theme.ink
                        font.family: Theme.font
                        font.pixelSize: 12
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: openArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.menuItem.activate();
                            popup.visible = false;
                        }
                    }
                }
            }
        }
    }
}
