// SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
// SPDX-FileCopyrightText: 2021-2022 Harald Sitter <sitter@kde.org>

import QtQuick
import QtQuick.Dialogs as Dialogs
import QtCore as Core
import QtMultimedia as Multimedia

import org.kde.kirigami as Kirigami
import org.kde.config as KConfig
import org.kde.ki18n

import org.kde.dragon

Kirigami.ApplicationWindow {
    id: appWindow

    property PlayerPage playerPage: PlayerPage {
        fullscreenAction: mpris2.fullscreenAction
    }

    property MPRIS2 mpris2: MPRIS2 {
        id: mpris2
        player: appWindow.playerPage.player

        property Kirigami.Action kQuit: Kirigami.Action {
            fromQAction: mpris2.quitAction
            onTriggered: appWindow.close()
        }

        property Kirigami.Action kRaise: Kirigami.Action {
            fromQAction: mpris2.raiseAction
            onTriggered: appWindow.raise()
        }
    }

    property FileOpen fileDialog: FileOpen {
        onAccepted: {
            appWindow.settings.lastFolder = currentFolder
            playerPage.openUrl(selectedUrl)
        }
    }

    property Core.Settings settings: Core.Settings {
        property string lastFolder
        Component.onCompleted: {
            if (lastFolder.length > 0) { // only set if we have a value
                appWindow.fileDialog.currentFolder = lastFolder
            }
        }
    }

    property Kirigami.Action openAction: Kirigami.Action {
        text: i18nc("@action:button open file dialog", "Open…")
        icon.name: "document-open"
        onTriggered: appWindow.fileDialog.open(appWindow)
        tooltip: text
        shortcut: StandardKey.Open
    }

    color: playerPage.hasSource ? "black" : Kirigami.Theme.backgroundColor
    title: {
        if (!playerPage.player.source) {
            return ""
        }

        const metaData = playerPage.player.metaData

        const artists = metaData.value(Multimedia.MediaMetaData.ContributingArtist) || []
        const artistString = Qt.locale().createSeparatedList(artists)
        const title = metaData.value(Multimedia.mediaMetaData.Title) || ""

        if (artistString && title) {
            return KI18n.i18nc("@title:window Artist - Track Title", "%1 – %2", artistString, title);
        } else if (title) {
            return title
        } else if (playerPage.player.source) {
            return playerPage.player.source.toString().split('/').pop()
        }
    }
    minimumWidth: Kirigami.Settings.isMobile ? 0 : Kirigami.Units.gridUnit * 30
    minimumHeight: Kirigami.Settings.isMobile ? 0 : Kirigami.Units.gridUnit * 22
    pageStack {
        initialPage: playerPage
        globalToolBar {
            style: Kirigami.ApplicationHeaderStyle.ToolBar
            showNavigationButtons: Kirigami.ApplicationHeaderStyle.ShowBackButton
        }
    }

    KConfig.WindowStateSaver {
        configGroupName: "MainWindow"
    }

    Component.onCompleted: {
        if (Application.arguments.length < 2) {
            return
        }
        const url = Qt.resolvedUrl(Application.arguments[1], new QtObject() /* don't resolve relative to qrc:/ (the engine's base url) */)
        playerPage.openUrl(url)
    }
}
