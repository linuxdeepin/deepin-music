// SPDX-FileCopyrightText: 2023 - 2026 UnionTech Software Technology Co., Ltd.
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.11
import org.deepin.dtk 1.0

Popup {
    property var songList: []
    property ListModel artistModel: ListModel{}
    property ListModel albumModel: ListModel{}
    property string pattern: ""

    property int itemHeight: 40
    property int selectedIndex: -1
    property int resultCount: (songList == null ? 0 : songList.length) + artistModel.count + albumModel.count

    signal searchItemTriggered(string value, int type)

    id: searchResultRect
    width: 360

    // Moves the keyboard selection by offset, wrapping around available results.
    function moveSelection(offset) {
        if (resultCount <= 0)
            return

        if (selectedIndex < 0) {
            selectedIndex = offset > 0 ? 0 : resultCount - 1
            return
        }

        selectedIndex = (selectedIndex + offset + resultCount) % resultCount
    }

    // Activates the currently selected result and returns whether activation succeeded.
    function activateSelection() {
        if (selectedIndex < 0 || selectedIndex >= resultCount)
            return false

        var songCount = songList == null ? 0 : songList.length
        if (selectedIndex < songCount) {
            searchItemTriggered(songList[selectedIndex], 0)
            return true
        }

        var artistIndex = selectedIndex - songCount
        if (artistIndex < artistModel.count) {
            searchItemTriggered(artistModel.get(artistIndex).name, 1)
            return true
        }

        searchItemTriggered(albumModel.get(artistIndex - artistModel.count).name, 2)
        return true
    }

    height: (songList == null ? 0 : songList.length + artistModel.count + albumModel.count) * itemHeight + 110
    leftPadding: 8
    rightPadding: 8
    topPadding: 8
    bottomPadding: 8

    Column {
        width: parent.width
        height:parent.height

        MenuSeparator {
            text: qsTr("Songs")
            anchors.left: parent.left
            anchors.leftMargin: 30
            visible: (songList == null || songList.length == 0) ? false : true
        }

        Repeater {
            model: songList
            delegate: resultItemTextDelegate
        }

        MenuSeparator {
            text: qsTr("Artists")
            anchors.left: parent.left
            anchors.leftMargin: 30
            visible: artistModel.count === 0 ? false : true
        }
        Repeater {
           model: artistModel
           delegate: resultItemImgDelegate
        }

        MenuSeparator {
            text: qsTr("Albums")
            anchors.left: parent.left
            anchors.leftMargin: 30
            visible: albumModel.count === 0 ? false : true
        }
        Repeater {
            model: albumModel
            delegate: resultItemImgDelegate
        }
    }

    Component {
        id: resultItemTextDelegate
        Rectangle {
            id: itemRect
            Accessible.name: "SearchResultDialog_TextItemRect"
            Accessible.role: Accessible.Pane
            property int resultIndex: index
            width: parent.width
            height: itemHeight
            radius: 6
            color: "#00000000"
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: palette.highlight
                visible: searchResultRect.selectedIndex === itemRect.resultIndex
            }
            Row {
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                leftPadding: 30
                Label {
                    width: parent.width - 30 * 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: songList[index]
                    elide: Text.ElideMiddle
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: {
                    itemRect.color = palette.highlight
                }
                onExited: {
                    itemRect.color = "transparent"
                }
                onClicked: {
                    searchItemTriggered(songList[index], 0)
                    searchResultRect.visible = false
                }
            }
        }
    }

    Component {
        id: resultItemImgDelegate
        Rectangle {
            id: itemRect
            Accessible.name: "SearchResultDialog_ImgItemRect"
            Accessible.role: Accessible.Pane
            property int resultIndex: (model.type === "album"
                                       ? (searchResultRect.songList == null ? 0 : searchResultRect.songList.length)
                                         + searchResultRect.artistModel.count
                                       : (searchResultRect.songList == null ? 0 : searchResultRect.songList.length)) + index
            width: parent.width
            height: itemHeight
            radius: 6
            color: "#00000000"
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: palette.highlight
                visible: searchResultRect.selectedIndex === itemRect.resultIndex
            }
            Row {
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                leftPadding: 30
                Image {
                    width: 34
                    height: 34
                    anchors.verticalCenter: parent.verticalCenter
                    sourceSize: Qt.size(34, 34)
                    source: "file:///" + coverUrl
                    cache: false
                }
                Label {
                    width: parent.width - 44 - 30 * 2
                    anchors.verticalCenter: parent.verticalCenter
                    text: name
                    elide: Text.ElideMiddle
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: {
                    itemRect.color = palette.highlight
                }
                onExited: {
                    itemRect.color = "transparent"
                }
                onClicked: {
                    var type = 0

                    if (model.type === "artist")
                        type = 1
                    else if (model.type === "album")
                        type = 2

                    searchItemTriggered(model.name, type)
                    searchResultRect.visible = false
                }
            }
        }
    }
}
