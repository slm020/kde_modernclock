import QtQml 2.15
import QtQuick 2.0
import QtQuick.Layouts 1.0
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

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

        // Updating time every minute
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
                display_day.text = Qt.formatDate(curDate, "dddd").toUpperCase()
                display_date.text = Qt.formatDate(curDate, dateFormat).toUpperCase()
                display_time.text = timeCharacter + " " + Qt.formatTime(curDate, time_format) + " " + timeCharacter
            }

            
        }

        // Main Content
        // Display order of the three lines, indexed by cfg line_order.
        // Each entry lists the row (0 = top) of [day, date, time].
        readonly property var rowsForOrder: [
            [0, 1, 2], // Day, Date, Time
            [0, 2, 1], // Day, Time, Date
            [1, 0, 2], // Date, Day, Time
            [2, 0, 1], // Date, Time, Day
            [1, 2, 0], // Time, Day, Date
            [2, 1, 0]  // Time, Date, Day
        ]
        property var rows: rowsForOrder[Math.max(0, Math.min(5, plasmoid.configuration.line_order))]

        // Lines are positioned by hand (not with a Layout) so that changing
        // the order or gap in the settings re-flows instantly.
        Item {
            id: container
            anchors.centerIn: parent

            readonly property real gap: plasmoid.configuration.line_gap
            readonly property var lines: [display_day, display_date, display_time]

            // Y position of line `idx`: heights of the visible lines above it + gaps
            function yFor(idx) {
                var y = 0
                for (var i = 0; i < lines.length; i++) {
                    if (i !== idx && lines[i].visible && rows[i] < rows[idx])
                        y += lines[i].implicitHeight + gap
                }
                return y
            }

            implicitWidth: Math.max(
                display_day.visible ? display_day.implicitWidth : 0,
                display_date.visible ? display_date.implicitWidth : 0,
                display_time.visible ? display_time.implicitWidth : 0)
            implicitHeight: {
                var h = 0, n = 0
                for (var i = 0; i < lines.length; i++) {
                    if (lines[i].visible) { h += lines[i].implicitHeight; n++ }
                }
                return h + Math.max(0, n - 1) * gap
            }
            width: implicitWidth
            height: implicitHeight

            // The day ("Tuesday", "Wednesday" etc..)
            PlasmaComponents.Label {
                id: display_day
                x: (container.width - width) / 2
                y: container.yFor(0)
                
                // visible
                visible: plasmoid.configuration.show_day

                // font settings
                font.pixelSize: plasmoid.configuration.day_font_size
                font.letterSpacing: plasmoid.configuration.day_letter_spacing
                font.family: font_anurati.name
                color: plasmoid.configuration.day_font_color
                horizontalAlignment: Text.AlignHCenter 
            }

            // The Date
            PlasmaComponents.Label {
                id: display_date
                x: (container.width - width) / 2
                y: container.yFor(1)

                // visibility
                visible: plasmoid.configuration.show_date

                // font settings
                font.pixelSize: plasmoid.configuration.date_font_size
                font.letterSpacing: plasmoid.configuration.date_letter_spacing
                font.family: font_poppins.name
                color: plasmoid.configuration.date_font_color
                horizontalAlignment: Text.AlignHCenter
            }

            // The Time
            PlasmaComponents.Label {
                id: display_time
                x: (container.width - width) / 2
                y: container.yFor(2)

                // visibility
                visible: plasmoid.configuration.show_time

                // font settings
                font.pixelSize: plasmoid.configuration.time_font_size
                font.family: font_poppins.name
                color: plasmoid.configuration.time_font_color
                font.letterSpacing: plasmoid.configuration.time_letter_spacing
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
