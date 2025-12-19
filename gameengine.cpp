#include "gameengine.h"
#include <QRandomGenerator>
#include <QSettings>

GameEngine::GameEngine(QObject *parent)
    : QObject(parent)
{
    connect(&m_timer, &QTimer::timeout, this, &GameEngine::gameStep);

    loadSettings();
    m_timer.setInterval(m_speedMs);

    initGame();

    emit highScoreChanged();
    emit speedMsChanged();
    emit darkThemeChanged();
}

void GameEngine::loadSettings()
{
    QSettings s;
    m_highScore = s.value("highScore", 0).toInt();

    int ms = s.value("speedMs", 150).toInt();
    if (ms < 60) ms = 60;
    if (ms > 400) ms = 400;
    m_speedMs = ms;

    m_darkTheme = s.value("darkTheme", true).toBool();
}

void GameEngine::saveHighScore()
{
    QSettings s;
    s.setValue("highScore", m_highScore);
}

void GameEngine::saveSpeed()
{
    QSettings s;
    s.setValue("speedMs", m_speedMs);
}

void GameEngine::saveTheme()
{
    QSettings s;
    s.setValue("darkTheme", m_darkTheme);
}

QVector<int> GameEngine::snakeCells() const
{
    QVector<int> out;
    out.reserve(m_snake.size());
    for (const auto &p : m_snake)
        out.push_back(toCell(p));
    return out;
}

int GameEngine::foodCell() const
{
    return toCell(m_food);
}

void GameEngine::start()
{
    if (m_running) return;
    m_running = true;
    emit runningChanged();
    m_timer.start();
}

void GameEngine::pause()
{
    if (!m_running) return;
    m_running = false;
    emit runningChanged();
    m_timer.stop();
}

void GameEngine::reset()
{
    pause();
    initGame();
    emit scoreChanged();
    emit fieldChanged();
}

void GameEngine::setSpeedPreset(int preset)
{
    if (preset == 0) setSpeedMs(220);
    else if (preset == 2) setSpeedMs(90);
    else setSpeedMs(150);
}

void GameEngine::setSpeedMs(int ms)
{
    if (ms < 60) ms = 60;
    if (ms > 400) ms = 400;
    if (m_speedMs == ms) return;

    m_speedMs = ms;
    m_timer.setInterval(m_speedMs);
    saveSpeed();
    emit speedMsChanged();
}

void GameEngine::setDarkTheme(bool v)
{
    if (m_darkTheme == v) return;
    m_darkTheme = v;
    saveTheme();
    emit darkThemeChanged();
}

void GameEngine::setDirection(int dir)
{
    if (dir < 0 || dir > 3) return;

    // запрет разворота на 180°
    if ((m_dir == 0 && dir == 2) ||
        (m_dir == 2 && dir == 0) ||
        (m_dir == 1 && dir == 3) ||
        (m_dir == 3 && dir == 1))
        return;

    m_nextDir = dir;
}

void GameEngine::initGame()
{
    m_score = 0;
    m_dir = 0;
    m_nextDir = 0;

    m_snake.clear();
    int y = m_rows / 2;
    int x = m_cols / 2;
    m_snake.append(QPoint(x, y));
    m_snake.append(QPoint(x - 1, y));
    m_snake.append(QPoint(x - 2, y));

    spawnFood();
}

int GameEngine::toCell(const QPoint &p) const
{
    return p.y() * m_cols + p.x();
}

bool GameEngine::isSnake(const QPoint &p) const
{
    for (const auto &s : m_snake)
        if (s == p) return true;
    return false;
}

QPoint GameEngine::wrap(const QPoint &p) const
{
    int x = p.x();
    int y = p.y();

    if (x < 0) x = m_cols - 1;
    if (x >= m_cols) x = 0;
    if (y < 0) y = m_rows - 1;
    if (y >= m_rows) y = 0;

    return QPoint(x, y);
}

void GameEngine::spawnFood()
{
    for (int i = 0; i < 10000; ++i) {
        QPoint c(QRandomGenerator::global()->bounded(m_cols),
                 QRandomGenerator::global()->bounded(m_rows));
        if (!isSnake(c)) {
            m_food = c;
            return;
        }
    }
}

void GameEngine::gameStep()
{
    m_dir = m_nextDir;

    QPoint head = m_snake.first();
    QPoint next = head;

    switch (m_dir) {
    case 0: next.rx()++; break;
    case 1: next.ry()++; break;
    case 2: next.rx()--; break;
    case 3: next.ry()--; break;
    }

    if (m_wrapWalls)
        next = wrap(next);

    bool willEat = (next == m_food);

    QPoint tail = m_snake.last();
    bool hitSelf = isSnake(next) && !( !willEat && next == tail );

    if (hitSelf) {
        pause();
        emit gameOver();
        return;
    }

    m_snake.prepend(next);

    if (willEat) {
        m_score += 10;
        emit scoreChanged();

        if (m_score > m_highScore) {
            m_highScore = m_score;
            saveHighScore();
            emit highScoreChanged();
        }

        spawnFood();
    } else {
        m_snake.removeLast();
    }

    emit fieldChanged();
}
