import QtQml 2.15
import QtQuick 2.0
import QtQuick.Layouts 1.0
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import "format.js" as Fmt

PlasmoidItem {
    id: root
    
    
    // setting background as transparent with a drop shadow
    Plasmoid.backgroundHints: PlasmaCore.Types.ShadowBackground | PlasmaCore.Types.ConfigurableBackground
    
    // loading fonts
    FontLoader {
        id: font_anurati
        source: "../fonts/Anurati.otf"
    }
    FontLoader {
        id: font_poppins
        source: "../fonts/Poppins.ttf"
    }
    

    // setting preferred size
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {

        // applet default size
        Layout.minimumWidth: container.implicitWidth
        Layout.minimumHeight: container.implicitHeight
        Layout.preferredWidth: Layout.minimumWidth
        Layout.preferredHeight: Layout.minimumHeight

        // The three pieces of text, updated every minute
        property string dayText: ""
        property string dateText: ""
        property string timeText: ""

        Plasma5Support.DataSource {
            id: dataSource
            engine: "time"
            connectedSources: ["Local"]
            intervalAlignment: Plasma5Support.Types.AlignToMinute
            interval: 60000

            property bool use24HourFormat: plasmoid.configuration.use_24_hour_format
            property string timeCharacter: plasmoid.configuration.time_character
            property string dateFormat: plasmoid.configuration.date_format

            onUse24HourFormatChanged: dataChanged()
            onTimeCharacterChanged: dataChanged()
            onDateFormatChanged: dataChanged()

            onDataChanged: {
                var time_format = use24HourFormat ? "hh:mm" : "hh:mm AP"
                var curDate = dataSource.data["Local"]["DateTime"]
                dayText = Qt.formatDate(curDate, "dddd").toUpperCase()
                dateText = Qt.formatDate(curDate, Fmt.fixDateFormat(dateFormat)).toUpperCase()
                timeText = timeCharacter + " " + Qt.formatTime(curDate, time_format) + " " + timeCharacter
            }
        }

        // Layout: "day|date|time" = one item per line; "time,date|day" = time and
        // date side by side on line 1, day on line 2. Empty lines are skipped.
        readonly property var lineList: {
            var out = [], seen = {}
            var parts = plasmoid.configuration.layout.split("|")
            for (var i = 0; i < parts.length; i++) {
                var items = parts[i].split(",").filter(function (n) {
                    if (n !== "day" && n !== "date" && n !== "time") return false
                    if (seen[n]) return false
                    seen[n] = true
                    return true
                })
                if (items.length > 0) out.push(items)
            }
            // an item that is switched on but missing from the layout still shows
            var missing = ["day", "date", "time"].filter(function (n) {
                return !seen[n] && plasmoid.configuration["show_" + n]
            })
            if (missing.length > 0) out.push(missing)
            return out
        }

        function isShown(kind) {
            return plasmoid.configuration["show_" + kind]
        }

        Column {
            id: container
            anchors.centerIn: parent
            spacing: plasmoid.configuration.line_gap

            Repeater {
                model: lineList
                delegate: RowLayout {
                    id: lineRow
                    required property var modelData
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: plasmoid.configuration.item_gap
                    // a line whose items are all hidden takes no room (or gap)
                    visible: modelData.some(function (k) { return isShown(k) })

                    Repeater {
                        model: lineRow.modelData
                        delegate: PlasmaComponents.Label {
                            required property string modelData
                            readonly property string kind: modelData
                            readonly property string fam: plasmoid.configuration[kind + "_font_family"]

                            visible: isShown(kind)
                            text: kind === "day" ? dayText : kind === "date" ? dateText : timeText
                            font.pixelSize: plasmoid.configuration[kind + "_font_size"]
                            font.letterSpacing: plasmoid.configuration[kind + "_letter_spacing"]
                            font.family: fam !== "" ? fam : (kind === "day" ? font_anurati.name : font_poppins.name)
                            font.bold: plasmoid.configuration[kind + "_font_bold"]
                            color: plasmoid.configuration[kind + "_font_color"]
                            horizontalAlignment: Text.AlignHCenter
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}
