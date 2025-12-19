import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    property var engine

    height: 64
    radius: 16

    color: engine && engine.darkTheme ? "#171a22" : "#f3f4f6"
    border.color: engine && engine.darkTheme ? "#2a2f3a" : "#d1d5db"
    border.width: 1

    function fg() { return engine && engine.darkTheme ? "#ffffff" : "#111827" }
    function sub() { return engine && engine.darkTheme ? "#cbd5e1" : "#374151" }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter

            Text {
                text: engine ? ("Счёт: " + engine.score) : "Счёт: -"
                color: fg()
                font.pixelSize: 18
                font.bold: true
            }
            Text {
                text: engine ? ("Рекорд: " + engine.highScore) : "Рекорд: -"
                color: sub()
                font.pixelSize: 13
            }
        }

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            radius: 1
            color: engine && engine.darkTheme ? "#2a2f3a" : "#d1d5db"
        }

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter

            Text { text: "Скорость"; color: sub(); font.pixelSize: 12 }

            ComboBox {
                id: speedBox
                model: ["Медленно", "Нормально", "Быстро"]
                Layout.preferredWidth: 140
                enabled: !!engine

                Component.onCompleted: {
                    if (!engine) return
                    if (engine.speedMs >= 190) currentIndex = 0
                    else if (engine.speedMs <= 110) currentIndex = 2
                    else currentIndex = 1
                }

                onActivated: {
                    if (!engine) return
                    engine.setSpeedPreset(currentIndex)
                }
            }
        }

        ColumnLayout {
            spacing: 2
            Layout.alignment: Qt.AlignVCenter

            Text { text: "Тема"; color: sub(); font.pixelSize: 12 }

            Switch {
                text: engine && engine.darkTheme ? "Тёмная" : "Светлая"
                checked: engine ? engine.darkTheme : true
                enabled: !!engine
                onToggled: if (engine) engine.darkTheme = checked
            }
        }

        Item { Layout.fillWidth: true }

        Button {
            id: startBtn
            text: engine && engine.running ? "Пауза" : "Старт"
            enabled: !!engine
            Layout.alignment: Qt.AlignVCenter

            contentItem: Text {
                text: startBtn.text
                color: "white"
                font.pixelSize: 14
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                radius: 12
                color: "#2563eb"
                opacity: startBtn.enabled ? 1.0 : 0.5
            }

            onClicked: {
                if (!engine) return
                engine.running ? engine.pause() : engine.start()
            }
        }

        Button {
            id: resetBtn
            text: "Сброс"
            enabled: !!engine
            Layout.alignment: Qt.AlignVCenter

            contentItem: Text {
                text: resetBtn.text
                color: "#111827"
                font.pixelSize: 14
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                radius: 12
                color: "#fbbf24"
                opacity: resetBtn.enabled ? 1.0 : 0.5
            }

            onClicked: if (engine) engine.reset()
        }
    }
}
