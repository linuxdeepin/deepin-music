// SPDX-FileCopyrightText: 2023-2026 UnionTech Software Technology Co., Ltd.
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls

import org.deepin.dtk 1.0

import "../musicbaseandsonglist"
import "../musicList"
import "../singerlist"
import "../playlist"
import "../albumlist"

Rectangle {
    Component { id: allMusicList ;AllMusicList{ Accessible.name: "MusicContentWindow_AllMusicListComponent"; Accessible.role: Accessible.Pane } }
    Component { id: albumView ;AlbumView{ Accessible.name: "Component_AlbumView"; Accessible.role: Accessible.Pane } }
    Component { id: artistView ;ArtistView{ Accessible.name: "Component_ArtistView"; Accessible.role: Accessible.Pane } }
    Component { id: favouriteSongsList ;AllMusicList{listHash: "fav"; listTitle: qsTr("My Favorites"); Accessible.name: "MusicContentWindow_FavoritesListComponent"; Accessible.role: Accessible.Pane} }

    id: contentWindow
    color: "transparent"
    signal clickPlayAllBtn()

    MusicBaselistview {
        id: musicBaselist
        width: parent.width > 600 ? 220 : 0  // 窗口太小时隐藏侧边栏
        visible: parent.width > 600
        height: parent.height/* - 70*/
        Accessible.name: "MusicBaselist"
        Accessible.role: Accessible.Pane
        anchors {
            left: parent.left
            top: parent.top
            topMargin: 50
        }
    }
    StackView {
        id: listViewStackView
        Accessible.name: "MusicContentWindow_ListViewStackView"
        Accessible.role: Accessible.Pane
        width: parent.width - musicBaselist.width
        height: parent.height - 70
        anchors.left: musicBaselist.right
        anchors.top: parent.top
        anchors.topMargin: 50
        clip: true
        initialItem: AllMusicList{ Accessible.name: "MusicContentWindow_AllMusicList"; Accessible.role: Accessible.Pane }
    }

    function onSearchResultItemChanged(text, type) {
        globalVariant.curListPage = "search"
        var item = listViewStackView.find(function(item, index) { return item.objectName === "search" })
        if(item !== null){
            item.updateSearchResultInfo(text, type)
            listViewStackView.pop(item);
            return;
        }

        listViewStackView.push(Qt.resolvedUrl("SearchResultWindow.qml"), {pattern:text, curIndex: type});
    }

    function selectAll() {
        var item = listViewStackView.currentItem;
        if (item && item.objectName !== "artist" && item.objectName !== "album") {
            item.selectAll();
        }
    }

    Connections {
        target: musicBaselist;
        function onMusicBaselistChanged(type, displayName) {
            globalVariant.globalSwitchButtonStatus = 0; //初始化切换按钮状态
            globalVariant.curListPage = type
            var item = listViewStackView.find(function(item, index) { return item.objectName === type })
            if(item !== null){
                if(item.objectName === "artist" || item.objectName === "album"){
                    item.returnUpperlevelView(); //回到上一级页面
                }
                listViewStackView.pop(item);
                return;
            }
            if(type == "all"){        
                listViewStackView.push(allMusicList);
            }else if (type == "artist"){
               listViewStackView.push(artistView);
            }else if (type == "album"){
                listViewStackView.push(albumView);
            }else if(type == "fav"){
               listViewStackView.push(favouriteSongsList);
            }else{
                listViewStackView.push(Qt.resolvedUrl("../musicList/AllMusicList.qml"), {listHash:type, listTitle:displayName});
            }
        }
    }
    Connections {
        target: globalVariant
        function onUpdateCurrentPlaylistTitleName(name, curHash) {
            var item = listViewStackView.find(function(item, index) { return item.objectName === curHash }); //重命名后，更新列表标题名
            if(item !== null){
                item.listTitle = name;
                return;
            }
        }
    }
}
