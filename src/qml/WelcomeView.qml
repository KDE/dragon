// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
// SPDX-FileCopyrightText: 2022 Harald Sitter <sitter@kde.org>
// SPDX-FileCopyrightText: 2025 Nate Graham <nate@kde.org>
// SPDX-FileCopyrightText: 2026 Kai Uwe Broulik <kde@broulik.de>

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami
import org.kde.config as KConfig

// Not a ColumnLayout because that doesn't like animated size changes, see recentFilesColumn below.
Column {
    id: welcomeView

    signal urlClicked(url : url)

    required property KConfig.RecentFilesModel model

    spacing: Kirigami.Units.largeSpacing
    width: Kirigami.Units.gridUnit * 22

    RowLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            Layout.preferredWidth: Kirigami.Units.iconSizes.enormous
            Layout.preferredHeight: Kirigami.Units.iconSizes.enormous
            source: "dragonplayer"
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: Kirigami.Units.largeSpacing

            Kirigami.Heading {
                Layout.fillWidth: true
                text: i18nc("@title", "Welcome to Dragon Player")
                wrapMode: Text.Wrap
                type: Kirigami.Heading.Primary
            }

            QQC.Label {
                Layout.fillWidth: true
                text: i18nc("@info", "Dragon Player is a simple video player. Open a video to get started:")
                wrapMode: Text.Wrap
            }
        }
    }

    Item {
        width: parent.width
        // Don't show a history when there is nothing to show and when the user clears it, collapse it animated.
        height: recentFilesList.count > 0 ? recentFilesColumn.implicitHeight : 0
        clip: height < recentFilesColumn.implicitHeight
        visible: height > 0
        Behavior on height {
            NumberAnimation {
                duration: Kirigami.Units.shortDuration
                easing.type: Easing.InOutQuad
            }
        }

        ColumnLayout {
            id: recentFilesColumn
            width: parent.width
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Kirigami.Heading {
                    Layout.fillWidth: true
                    level: 2
                    text: i18nc("@title", "Recent Files")
                }

                QQC.Button {
                    display: QQC.Button.IconOnly
                    icon.name: "edit-clear-history-symbolic"
                    text: i18nc("@action:button", "Clear Recent Files")
                    onClicked: welcomeView.model.clear()
                }
            }

            QQC.ScrollView {
                Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 8

                Kirigami.StyleHints.showFramedBackground: true

                ListView {
                    id: recentFilesList
                    model: welcomeView.model
                    activeFocusOnTab: true
                    delegate: QQC.ItemDelegate {
                        id: delegate
                        required property var model
                        required property url url
                        required property string decoration
                        required property string toolTip
                        width: ListView.view.width
                        text: model.display
                        icon.name: decoration

                        onClicked: welcomeView.urlClicked(url)

                        QQC.ToolTip.text: delegate.toolTip
                    }
                }
            }
        }
    }

    QQC.Button {
        anchors.horizontalCenter: parent.horizontalCenter
        text: i18nc("@action:button", "Open Video File or Network Stream")
        icon.name: appWindow.openAction.icon.name
        onClicked: appWindow.openAction.trigger()
    }
}
