// SPDX-FileCopyrightText: 2023 - 2026 UnionTech Software Technology Co., Ltd.
//
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.11
import QtQuick.Layouts 1.11
import QtQuick.Controls 2.4
import QtQml.Models 2.11
import org.deepin.dtk 1.0
import audio.global 1.0

Rectangle{
    property string title
    property string pageHash
    property string musicinfo
    property bool gridAndlistViewModel: false
    property bool isDefault: true
    property int m_viewType: 0 // 0为icon、1为list
    property int sortType: DmGlobal.SortByNull
    property bool isPlayAll: false
    property bool _restoringViewType: false  //恢复显示模式时屏蔽切换动画信号

    signal viewChanged(var type)

    anchors.horizontalCenter: parent.horizontalCenter
    color: "transparent"
    Row {
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: 10
        spacing: 10
        FloatingButton {
            id: palyBtn
            Accessible.name: "ToolButtonItem_PlayAllButton"
            Accessible.role: Accessible.Button
            enabled: isPlayAll
            width: 28; height: 28
            icon.name: "headline_play_all"
            icon.width: 28
            icon.height: 28
            Accessible.name: qsTr("播放全部")
            Accessible.role: Accessible.Button
            ToolTip {
                visible: palyBtn.hovered
                text: qsTr("Play All")
            }
            onClicked: {
                globalVariant.clickPlayAllBtn();
                Presenter.playPlaylist(pageHash);
            }
        }
        Label {
            id: buttonLable
            text: title
            textFormat: Text.PlainText
            font: DTK.fontManager.t4
        }
        Label {
            topPadding: 4
            font: DTK.fontManager.t8
            text: musicinfo
            anchors.verticalCenter: buttonLable.verticalCenter
            color: "#7C7C7C"
        }
    }
    SortMenu{
        id: dataSort
        sortPageHash: pageHash
        pageSortType: sortType
        pageTitle: title
        Accessible.name: qsTr("排序")
        Accessible.role: Accessible.Button
    }
    ButtonGroup{ buttons: row.children }
    Row {
        id: row
        anchors.right: dataSort.left; anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        ToolButton {
            id: gridViewButton
            width: 36; height: 36
            icon.name: "view_Grid"
            visible: gridAndlistViewModel
            checkable: true;
            Accessible.name: qsTr("平铺")
            Accessible.role: Accessible.CheckBox
            onClicked: {
                m_viewType = 0
                console.log("gridViewButton is clicked");
            }
        }
        ToolButton {
            id: listViewButton
            width: 36; height: 36
            icon.name: "view_list"
            visible: gridAndlistViewModel
            checkable: true;
            Accessible.name: qsTr("列表")
            Accessible.role: Accessible.CheckBox
            onClicked: {
                m_viewType = 1;
                //console.log("listViewButton is clicked");
            }
        }
    }
    function updateViewButtonChecked() {
        gridViewButton.checked = (m_viewType === 0)
        listViewButton.checked = (m_viewType === 1)
    }
    function restoreViewMode(mode) {
        //由 AlbumView 在视图布局 settle 后调用，静默恢复 m_viewType 并同步按钮选中态
        _restoringViewType = true
        m_viewType = mode
        _restoringViewType = false
        updateViewButtonChecked()
    }
    onM_viewTypeChanged: {
        if (_restoringViewType)
            return
        if (gridAndlistViewModel)
            globalVariant.albumDisplayMode = m_viewType
        updateViewButtonChecked()
        viewChanged(m_viewType)
    }
}
