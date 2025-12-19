import QtQuick

Item {
    id: root
    property var engine

    // принудительно перерисовать при создании/смене engine
    Component.onCompleted: canvas.requestPaint()
    onEngineChanged: canvas.requestPaint()

    function bg() { return engine && engine.darkTheme ? "#0f1216" : "#ffffff" }
    function grid() { return engine && engine.darkTheme ? "rgba(255,255,255,0.06)" : "rgba(0,0,0,0.10)" }
    function snakeHead() { return engine && engine.darkTheme ? "#66ff99" : "#16a34a" }
    function snakeBody() { return engine && engine.darkTheme ? "#22cc66" : "#22c55e" }
    function foodColor() { return engine && engine.darkTheme ? "#ffcc00" : "#f59e0b" }

    Canvas {
        id: canvas
        anchors.fill: parent
        renderTarget: Canvas.Image  // стабильнее на некоторых системах

        onPaint: {
            const ctx = getContext("2d")
            const w = width
            const h = height
            ctx.clearRect(0, 0, w, h)

            // если engine ещё не пришёл — просто фон
            if (!engine) {
                ctx.fillStyle = "#202020"
                ctx.fillRect(0, 0, w, h)
                return
            }

            const cols = engine.cols
            const rows = engine.rows
            const cellW = w / cols
            const cellH = h / rows

            // фон
            ctx.fillStyle = bg()
            ctx.fillRect(0, 0, w, h)

            // сетка
            ctx.strokeStyle = grid()
            for (let r = 0; r <= rows; r++) {
                ctx.beginPath()
                ctx.moveTo(0, r * cellH)
                ctx.lineTo(w, r * cellH)
                ctx.stroke()
            }
            for (let c = 0; c <= cols; c++) {
                ctx.beginPath()
                ctx.moveTo(c * cellW, 0)
                ctx.lineTo(c * cellW, h)
                ctx.stroke()
            }

            // еда
            const food = engine.foodCell
            if (food >= 0) {
                const fx = (food % cols) * cellW
                const fy = Math.floor(food / cols) * cellH
                ctx.fillStyle = foodColor()
                ctx.fillRect(fx + 2, fy + 2, cellW - 4, cellH - 4)
            }

            // змейка
            const cells = engine.snakeCells
            for (let i = 0; i < cells.length; i++) {
                const c = cells[i]
                const x = (c % cols) * cellW
                const y = Math.floor(c / cols) * cellH
                ctx.fillStyle = (i === 0) ? snakeHead() : snakeBody()
                ctx.fillRect(x + 2, y + 2, cellW - 4, cellH - 4)
            }
        }
    }

    // перерисовка по сигналам
    Connections {
        target: engine
        function onFieldChanged() { canvas.requestPaint() }
        function onDarkThemeChanged() { canvas.requestPaint() }
    }

    // свайпы (для телефона)
    MultiPointTouchArea {
        anchors.fill: parent
        minimumTouchPoints: 1
        maximumTouchPoints: 1

        property real sx: 0
        property real sy: 0

        onPressed: (pts) => { sx = pts[0].x; sy = pts[0].y }
        onReleased: (pts) => {
            if (!engine) return
            const dx = pts[0].x - sx
            const dy = pts[0].y - sy
            if (Math.max(Math.abs(dx), Math.abs(dy)) < 20) return

            if (Math.abs(dx) > Math.abs(dy))
                engine.setDirection(dx > 0 ? 0 : 2)
            else
                engine.setDirection(dy > 0 ? 1 : 3)
        }
    }
}
