import QtQuick 2.15
import QtQuick.Layouts 1.0
import QtQuick.Controls 2.0
import QtQuick.Dialogs
import org.kde.kirigami 2.4 as Kirigami
import "format.js" as Fmt

Kirigami.ScrollablePage {
    id: appearancePage
    
    // properties
    property alias cfg_show_day: showDay.checked
    property alias cfg_show_date: showDate.checked
    property alias cfg_show_time: showTime.checked
    property alias cfg_day_font_size: dayFontSize.value
    property alias cfg_date_font_size: dateFontSize.value
    property alias cfg_time_font_size: timeFontSize.value
    property alias cfg_day_letter_spacing: dayLetterSpacing.value
    property alias cfg_day_font_color: dayFontColor.color
    property alias cfg_date_letter_spacing: dateLetterSpacing.value
    property alias cfg_time_letter_spacing: timeLetterSpacing.value
    property alias cfg_time_font_color: timeFontColor.color
    property alias cfg_use_24_hour_format: use24HourFormat.checked
    property alias cfg_time_character: timeCharacter.text
    property alias cfg_date_format: dateFormat.text
    property alias cfg_date_font_color: dateFontColor.color
    property string cfg_layout
    property alias cfg_item_gap: itemGap.value
    property alias cfg_day_font_family: dayFont.family
    property alias cfg_date_font_family: dateFont.family
    property alias cfg_time_font_family: timeFont.family
    property alias cfg_day_font_bold: dayFont.bold
    property alias cfg_date_font_bold: dateFont.bold
    property alias cfg_time_font_bold: timeFont.bold
    property alias cfg_line_gap: lineGap.value

    FontLoader { id: anuratiFont; source: "../fonts/Anurati.otf" }
    FontLoader { id: poppinsFont; source: "../fonts/Poppins.ttf" }

    // live sample text in the currently selected formats
    readonly property var now: new Date()
    readonly property string dayText: Qt.formatDate(now, "dddd").toUpperCase()
    readonly property string dateText: Qt.formatDate(now, Fmt.fixDateFormat(cfg_date_format)).toUpperCase()
    readonly property string timeText: cfg_time_character + " " +
        Qt.formatTime(now, cfg_use_24_hour_format ? "hh:mm" : "hh:mm AP") + " " + cfg_time_character

    Kirigami.FormLayout {
        Title {
            title: i18n("Layout")
        }
        Label {
            text: i18n("Drag Day, Date and Time between lines, or side by side on the same line:")
        }
        LayoutEditor {
            value: appearancePage.cfg_layout
            texts: ({ day: dayText, date: dateText, time: timeText })
            families: ({
                day: cfg_day_font_family !== "" ? cfg_day_font_family : anuratiFont.name,
                date: cfg_date_font_family !== "" ? cfg_date_font_family : poppinsFont.name,
                time: cfg_time_font_family !== "" ? cfg_time_font_family : poppinsFont.name })
            bolds: ({ day: cfg_day_font_bold, date: cfg_date_font_bold, time: cfg_time_font_bold })
            colors: ({ day: cfg_day_font_color, date: cfg_date_font_color, time: cfg_time_font_color })
            shown: ({ day: showDay.checked, date: showDate.checked, time: showTime.checked })
            onEdited: (v) => appearancePage.cfg_layout = v
        }
        NumberField {
            id: lineGap
            label: i18n("Vertical gap between lines (px, negative = closer)")
            from: -100
            to: 100
        }
        NumberField {
            id: itemGap
            label: i18n("Horizontal gap between items on a line (px)")
            from: -100
            to: 200
        }
        Title {
            title: i18n("Day")
        }
        RowLayout {
            Label {
                text: i18n("Show Day")
            }
            CheckBox {
                id: showDay
            }
        }
        FontPicker {
            id: dayFont
            sample: dayText
            defaultFamily: anuratiFont.name
            sampleColor: cfg_day_font_color
        }
        NumberField {
            id: dayFontSize
            label: i18n("Font Size")
        }
        NumberField {
            id: dayLetterSpacing
            label: i18n("Letter Spacing")
            from: -20
        }
        ColorDial {
            id: dayFontColor
            color: cfg_day_font_color
        }
        Title {
            title: i18n("Date")
        }
        RowLayout {
            Label {
                text: i18n("Show Date")
            }
            CheckBox {
                id: showDate
            }
        }
        FontPicker {
            id: dateFont
            sample: dateText
            defaultFamily: poppinsFont.name
            sampleColor: cfg_date_font_color
        }
        NumberField {
            id: dateFontSize
            label: i18n("Font Size")
        }
        NumberField {
            id: dateLetterSpacing
            label: i18n("Letter Spacing")
            from: -20
        }
        RowLayout {
            Label {
                text: i18n("Date format")
            }
            TextField {
                id: dateFormat
                ToolTip.visible: hovered
                ToolTip.text: i18n("e.g. dd MMM yyyy, ddd d MMM, dd/MM/yy. Use 'yy for an apostrophe before the year.")
            }
        }
        ColorDial {
            id: dateFontColor
            color: cfg_date_font_color
        }

        Title {
            title: i18n("Time")
        }
        RowLayout {
            Label {
                text: i18n("Show Time")
            }
            CheckBox {
                id: showTime
            }
        }
        FontPicker {
            id: timeFont
            sample: timeText
            defaultFamily: poppinsFont.name
            sampleColor: cfg_time_font_color
        }
        NumberField {
            id: timeFontSize
            label: i18n("Font Size")
        }
        NumberField {
            id: timeLetterSpacing
            label: i18n("Letter Spacing")
            from: -20
        }
        RowLayout {
            Label {
                text: i18n("Use 24 hour format")
            }
            CheckBox {
                id: use24HourFormat
            }
        }
        RowLayout {
            Label {
                text: i18n("Style Character")
            }
            TextField {
                id: timeCharacter
                maximumLength: 1
            }
        }
        ColorDial {
            id: timeFontColor
            color: cfg_time_font_color
        }
    }
}
