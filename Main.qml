import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: root
    width: 520
    height: 700
    visible: true
    title: "Змейка | Курсовой проект (QML + C++)"

    // стартуем игру при запуске
    Component.onCompleted: game.start()

    Column {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        // ===== Верхняя панель управления =====
        ControlsBar {
            width: parent.width
            engine: game
        }

        // ===== Игровое поле =====
        Rectangle {
            id: gameFrame
            width: parent.width
            height: width
            radius: 18
            color: game.darkTheme ? "#0f1117" : "#f9fafb"
            border.color: game.darkTheme ? "#2a2f3a" : "#d1d5db"
            border.width: 1

            GameView {
                anchors.fill: parent
                anchors.margins: 10
                engine: game
            }
        }

        // ===== Подсказка =====
        Text {
            text: "Управление: стрелки / WASD · Space — старт/пауза · R — сброс"
            opacity: 0.7
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            width: parent.width
            color: game.darkTheme ? "#cbd5e1" : "#374151"
        }
    }

    // ===== УПРАВЛЕНИЕ ЧЕРЕЗ SHORTCUT (НЕ ЗАВИСИТ ОТ ФОКУСА) =====
    Shortcut { sequence: "Space"; onActivated: game.running ? game.pause() : game.start() }
    Shortcut { sequence: "R";     onActivated: game.reset() }

    Shortcut { sequence: "Up";    onActivated: game.setDirection(3) }
    Shortcut { sequence: "Down";  onActivated: game.setDirection(1) }
    Shortcut { sequence: "Left";  onActivated: game.setDirection(2) }
    Shortcut { sequence: "Right"; onActivated: game.setDirection(0) }

    Shortcut { sequence: "W"; onActivated: game.setDirection(3) }
    Shortcut { sequence: "S"; onActivated: game.setDirection(1) }
    Shortcut { sequence: "A"; onActivated: game.setDirection(2) }
    Shortcut { sequence: "D"; onActivated: game.setDirection(0) }

    // ===== ОВЕРЛЕЙ "YOU DEAD" =====
    Rectangle {
        id: gameOverOverlay
        anchors.fill: parent
        visible: false
        color: "#000000"
        opacity: 0.65
        z: 100

        Rectangle {
            width: Math.min(parent.width * 0.85, 360)
            radius: 18
            color: game.darkTheme ? "#171a22" : "#ffffff"
            border.color: game.darkTheme ? "#2a2f3a" : "#d1d5db"
            border.width: 1
            anchors.centerIn: parent

            Column {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "YOU DEAD"
                    font.pixelSize: 28
                    font.bold: true
                    color: "#ff4d4d"
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }

                Text {
                    text: "Счёт: " + game.score + "\nРекорд: " + game.highScore
                    font.pixelSize: 16
                    opacity: 0.9
                    color: game.darkTheme ? "#e5e7eb" : "#111827"
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }

                Row {
                    spacing: 12
                    anchors.horizontalCenter: parent.horizontalCenter

                    Button {
                        text: "Заново"
                        onClicked: {
                            game.reset()
                            game.start()
                            gameOverOverlay.visible = false
                        }
                    }

                    Button {
                        text: "Закрыть"
                        onClicked: gameOverOverlay.visible = false
                    }
                }
            }
        }
    }

    // ===== СИГНАЛ О ПРОИГРЫШЕ =====
    Connections {
        target: game
        function onGameOver() {
            gameOverOverlay.visible = true
        }
    }
}
