import QtQuick 2.15
import QtQuick.Controls 2.0
import QtQuick.Layouts 1.15

// Font family + bold. An empty family means "the bundled default".
// Every font name in the list is drawn in that font, and `sample` (the real
// day / date / time text) is previewed in the chosen font.
RowLayout {
    id: picker
    property string family: ""
    property alias bold: boldBox.checked
    property string sample: ""
    property string defaultFamily: ""   // family used when `family` is empty
    property color sampleColor: "white"
    readonly property var families: [i18n("Default")].concat(Qt.fontFamilies())

    Label { text: i18n("Font") }
    ComboBox {
        id: combo
        model: picker.families
        implicitWidth: 220
        currentIndex: Math.max(0, picker.families.indexOf(picker.family))
        onActivated: picker.family = currentIndex === 0 ? "" : currentText
        delegate: ItemDelegate {
            required property string modelData
            required property int index
            width: combo.width
            highlighted: combo.highlightedIndex === index
            contentItem: Text {
                text: modelData
                font.family: index === 0 ? picker.defaultFamily : modelData
                font.pixelSize: 16
                color: parent.highlighted ? "white" : palette.text
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
    CheckBox { id: boldBox; text: i18n("Bold") }
    Rectangle {
        implicitWidth: 190
        implicitHeight: 38
        radius: 4
        color: "#1b1b1b"
        Text {
            anchors.centerIn: parent
            text: picker.sample
            color: picker.sampleColor
            font.family: picker.family !== "" ? picker.family : picker.defaultFamily
            font.bold: boldBox.checked
            font.pixelSize: 18
        }
    }
}
