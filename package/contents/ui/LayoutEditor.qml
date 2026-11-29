import QtQuick 2.15
import QtQuick.Controls 2.0
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.4 as Kirigami

// Drag the Day / Date / Time chips between three lines (and left/right within
// a line). `value` is the layout string, e.g. "time,date|day|".
Item {
    id: ed
    property string value: "day|date|time"
    // live preview data supplied by the settings page, keyed by day/date/time
    property var texts: ({ day: "DAY", date: "DATE", time: "TIME" })
    property var families: ({ day: "", date: "", time: "" })
    property var bolds: ({ day: false, date: false, time: false })
    property var colors: ({ day: "white", date: "white", time: "white" })
    property var shown: ({ day: true, date: true, time: true })
    signal edited(string newValue)
    property var chipRefs: ({})

    readonly property var kinds: ({ day: i18n("Day"), date: i18n("Date"), time: i18n("Time") })
    readonly property int rowHeight: Kirigami.Units.gridUnit * 2.8

    // parsed copy of `value`: array of 3 arrays. Hidden items are left out; items
    // that are shown but not in the layout yet are added (first empty line).
    readonly property var lines: {
        var parts = value.split("|")
        var out = [], seen = {}
        for (var i = 0; i < 3; i++) {
            var items = i < parts.length ? parts[i].split(",") : []
            out.push(items.filter(function (n) {
                if (kinds[n] === undefined || !shown[n] || seen[n]) return false
                seen[n] = true
                return true
            }))
        }
        var missing = ["day", "date", "time"].filter(function (n) { return shown[n] && !seen[n] })
        for (var m = 0; m < missing.length; m++) {
            var target = 2
            for (var j = 0; j < 3; j++) { if (out[j].length === 0) { target = j; break } }
            out[target].push(missing[m])
        }
        return out
    }

    implicitWidth: Kirigami.Units.gridUnit * 26
    implicitHeight: rowHeight * 3 + Kirigami.Units.smallSpacing * 2

    function commit(newLines) {
        edited(newLines.map(function (l) { return l.join(",") }).join("|"))
    }

    // move `kind` to line `toLine` at position `toIndex`
    function move(kind, toLine, toIndex) {
        var nl = lines.map(function (l) { return l.filter(function (k) { return k !== kind }) })
        // toIndex counted against the line without the dragged chip
        toIndex = Math.max(0, Math.min(toIndex, nl[toLine].length))
        nl[toLine].splice(toIndex, 0, kind)
        commit(nl)
    }

    Column {
        id: rowsCol
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Repeater {
            model: 3
            delegate: Rectangle {
                id: lineBox
                required property int index
                width: rowsCol.width
                height: ed.rowHeight
                radius: 6
                color: "transparent"
                border.width: 1
                border.color: dropHighlight === index ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor
                opacity: 1

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: i18n("Line %1", lineBox.index + 1)
                    color: Kirigami.Theme.disabledTextColor
                    visible: ed.lines[lineBox.index].length === 0
                }

                Row {
                    id: chipRow
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    spacing: 8

                    Repeater {
                        model: ed.lines[lineBox.index]
                        delegate: Rectangle {
                            id: chip
                            required property string modelData
                            required property int index
                            width: chipLabel.implicitWidth + 24
                            height: ed.rowHeight - 12
                            radius: 5
                            color: "#1b1b1b"
                            border.width: 1
                            border.color: Kirigami.Theme.highlightColor
                            Component.onCompleted: ed.chipRefs[modelData] = chip
                            opacity: ghost.kind === modelData && ghost.visible ? 0.3 : 1

                            Label {
                                id: chipLabel
                                anchors.centerIn: parent
                                text: ed.texts[chip.modelData]
                                color: ed.colors[chip.modelData]
                                font.family: ed.families[chip.modelData]
                                font.bold: ed.bolds[chip.modelData]
                                font.pixelSize: Kirigami.Units.gridUnit * 1.1
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.OpenHandCursor
                                preventStealing: true
                                property point grab
                                onPressed: (m) => {
                                    grab = Qt.point(m.x, m.y)
                                    var p = mapToItem(ed, 0, 0)
                                    ghost.kind = chip.modelData
                                    ghost.width = chip.width
                                    ghost.height = chip.height
                                    ghost.x = p.x
                                    ghost.y = p.y
                                    ghost.visible = true
                                }
                                onPositionChanged: (m) => {
                                    if (!pressed) return
                                    var p = mapToItem(ed, m.x, m.y)
                                    ghost.x = p.x - grab.x
                                    ghost.y = p.y - grab.y
                                    ed.dropHighlight = ed.lineAt(p.y)
                                }
                                onReleased: (m) => {
                                    var p = mapToItem(ed, m.x, m.y)
                                    ghost.visible = false
                                    ed.dropHighlight = -1
                                    var line = ed.lineAt(p.y)
                                    ed.move(chip.modelData, line, ed.indexAt(line, p.x, chip.modelData))
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    property int dropHighlight: -1

    function lineAt(y) {
        var l = Math.floor(y / (rowHeight + Kirigami.Units.smallSpacing))
        return Math.max(0, Math.min(2, l))
    }

    // insertion index in `line` for a drop at x, ignoring the dragged chip
    function indexAt(line, x, dragged) {
        var items = lines[line].filter(function (k) { return k !== dragged })
        for (var i = 0; i < items.length; i++) {
            var c = chipRefs[items[i]]
            if (!c) continue
            var cx = c.mapToItem(ed, 0, 0).x
            if (x < cx + c.width / 2) return i
        }
        return items.length
    }

    // floating copy of the chip while dragging
    Rectangle {
        id: ghost
        property string kind: ""
        visible: false
        radius: 5
        color: "#1b1b1b"
        border.width: 1
        border.color: Kirigami.Theme.highlightColor
        z: 10
        Label {
            anchors.centerIn: parent
            text: ghost.kind !== "" ? ed.texts[ghost.kind] : ""
            color: ghost.kind !== "" ? ed.colors[ghost.kind] : "white"
            font.family: ghost.kind !== "" ? ed.families[ghost.kind] : ""
            font.bold: ghost.kind !== "" ? ed.bolds[ghost.kind] : false
            font.pixelSize: Kirigami.Units.gridUnit * 1.1
        }
    }
}
