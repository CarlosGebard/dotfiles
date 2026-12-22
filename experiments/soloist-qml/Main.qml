import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: window
    width: open ? 468 : 56
height: Math.min(820, Screen.height - 80)
    x: Screen.width - width - 20
y: (Screen.height - height) / 2
    visible: true
color: "transparent"
flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    property bool open: true
    property string filter: ""
    readonly property color base: "#e60a0a0a"
readonly property color surface: "#d90e0e0e"
readonly property color fg: "#f1f1f1"
readonly property color muted: "#94f1f1f1"
readonly property color accent: "#d6d6d6"
    Component.onCompleted: { player.connectToSoloist()
player.refreshQueue() }
    Behavior on width { NumberAnimation { duration: 280
easing.type: Easing.OutCubic } }
    Behavior on x { NumberAnimation { duration: 280
easing.type: Easing.OutCubic } }
    function time(ms) { const s=Math.floor(ms/1000)
return Math.floor(s/60)+":"+String(s%60).padStart(2,"0") }
    Rectangle { anchors.fill: parent
radius: open ? 24 : 18
color: base
border.color: "#20ffffff"
        MouseArea { visible: !open
anchors.fill: parent
onClicked: open=true }
        ColumnLayout { visible: open
anchors.fill: parent
anchors.margins: 20
spacing: 12
            RowLayout { Layout.fillWidth: true
Text { text:"Soloist"
color:fg
font.pixelSize:20
font.bold:true }
Text { text:player.connected?"LIVE":"OFFLINE"
color:player.connected?"#8bd5ca":"#f9e2af"
font.pixelSize:10 }
Item { Layout.fillWidth:true }
Text { text:"󰍜"
color:muted
font.pixelSize:18
MouseArea { anchors.fill:parent
onClicked:open=false } } }
            Rectangle { Layout.fillWidth:true
Layout.preferredHeight:150
radius:16
color:surface
RowLayout { anchors.fill:parent
anchors.margins:12
spacing:12
                Rectangle { Layout.preferredWidth:126
Layout.preferredHeight:126
radius:12
color:"#20111111"
clip:true
Image { anchors.fill:parent
source:player.coverUrl
fillMode:Image.PreserveAspectCrop }
Text { anchors.centerIn:parent
visible:player.coverUrl.toString()===""
text:"󰎆"
color:accent
font.pixelSize:32 } }
                ColumnLayout { Layout.fillWidth:true
Text { text:player.title
color:fg
font.pixelSize:18
font.bold:true
Layout.fillWidth:true
elide:Text.ElideRight
wrapMode:Text.Wrap }
Text { text:player.artist
color:muted
font.pixelSize:12
Layout.fillWidth:true
elide:Text.ElideRight }
Item { Layout.fillHeight:true }
Text { text:player.connectionMessage
color:muted
font.pixelSize:10
Layout.fillWidth:true
elide:Text.ElideRight } }
            } }
            Slider { Layout.fillWidth:true
from:0
to:Math.max(1,player.durationMs)
value:player.positionMs
onMoved:player.seek(value) }
            RowLayout { Layout.fillWidth:true
Text { text:time(player.positionMs)
color:muted
font.pixelSize:10 }
Item { Layout.fillWidth:true }
Text { text:time(player.durationMs)
color:muted
font.pixelSize:10 } }
            RowLayout { Layout.alignment:Qt.AlignHCenter
spacing:24
Text { text:"󰒮"
color:accent
font.pixelSize:22
MouseArea { anchors.fill:parent
onClicked:player.previous() } }
Rectangle { width:46
height:38
radius:19
color:accent
Text { anchors.centerIn:parent
text:player.playing?"󰏤":"󰐊"
color:"#0e0e0e"
font.pixelSize:21 }
MouseArea { anchors.fill:parent
onClicked:player.togglePlayback() } }
Text { text:"󰒭"
color:accent
font.pixelSize:22
MouseArea { anchors.fill:parent
onClicked:player.next() } } }
            RowLayout { Layout.fillWidth:true
Text { text:"󰒟"
color:player.shuffle?fg:muted
font.pixelSize:17
MouseArea { anchors.fill:parent
onClicked:player.setShuffle(!player.shuffle) } }
Text { text:player.repeatMode==="track"?"󰑘":"󰑖"
color:player.repeatMode==="off"?muted:fg
font.pixelSize:17
MouseArea { anchors.fill:parent
onClicked:player.cycleRepeat() } }
Item { Layout.fillWidth:true }
Text { text:"󰕾"
color:muted }
Slider { Layout.preferredWidth:120
from:0
to:100
value:player.volume
onMoved:player.setVolume(value) } }
            Rectangle { Layout.fillWidth:true
height:1
color:"#20ffffff" }
            RowLayout { Layout.fillWidth:true
Text { text:"PLAYLISTS"
color:muted
font.pixelSize:10
font.bold:true }
Item { Layout.fillWidth:true }
Text { text:"󰑐"
color:accent
MouseArea { anchors.fill:parent
onClicked:player.refreshPlaylists() } } }
            TextField { Layout.fillWidth:true
placeholderText:"Buscar en tus playlists"
placeholderTextColor:muted
color:fg
onTextChanged:filter=text.toLowerCase()
background:Rectangle { radius:10
color:surface }
leftPadding:12 }
            Text { Layout.fillWidth:true
visible:player.playlistMessage!==""
text:player.playlistMessage
color:"#f9e2af"
font.pixelSize:10
wrapMode:Text.Wrap }
            ListView { Layout.fillWidth:true
Layout.fillHeight:true
clip:true
spacing:5
model:player.playlists
delegate:Rectangle { required property var modelData
property bool match:filter===""||modelData.name.toLowerCase().includes(filter)||modelData.owner.toLowerCase().includes(filter)
width:ListView.view.width
height:match?48:0
visible:match
radius:10
color:surface
RowLayout { anchors.fill:parent
anchors.margins:7
Text { text:modelData.name
color:fg
Layout.fillWidth:true
elide:Text.ElideRight }
Text { text:"󰐊"
color:accent } }
MouseArea { anchors.fill:parent
onClicked:player.playUri(modelData.uri) } } }
        }
    }
}
