#ifndef GAMEENGINE_H
#define GAMEENGINE_H

#include <QObject>
#include <QVector>
#include <QPoint>
#include <QTimer>

class GameEngine : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int rows READ rows CONSTANT)
    Q_PROPERTY(int cols READ cols CONSTANT)

    Q_PROPERTY(int score READ score NOTIFY scoreChanged)
    Q_PROPERTY(int highScore READ highScore NOTIFY highScoreChanged)
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)

    Q_PROPERTY(QVector<int> snakeCells READ snakeCells NOTIFY fieldChanged)
    Q_PROPERTY(int foodCell READ foodCell NOTIFY fieldChanged)

    Q_PROPERTY(int speedMs READ speedMs WRITE setSpeedMs NOTIFY speedMsChanged)
    Q_PROPERTY(bool darkTheme READ darkTheme WRITE setDarkTheme NOTIFY darkThemeChanged)

public:
    explicit GameEngine(QObject *parent = nullptr);

    int rows() const { return m_rows; }
    int cols() const { return m_cols; }

    int score() const { return m_score; }
    int highScore() const { return m_highScore; }
    bool running() const { return m_running; }

    QVector<int> snakeCells() const;
    int foodCell() const;

    int speedMs() const { return m_speedMs; }
    bool darkTheme() const { return m_darkTheme; }

    Q_INVOKABLE void start();
    Q_INVOKABLE void pause();
    Q_INVOKABLE void reset();
    Q_INVOKABLE void setDirection(int dir);   // 0=Right,1=Down,2=Left,3=Up
    Q_INVOKABLE void setSpeedPreset(int preset); // 0 slow, 1 normal, 2 fast

public slots:
    void setSpeedMs(int ms);
    void setDarkTheme(bool v);

signals:
    void scoreChanged();
    void highScoreChanged();
    void runningChanged();
    void fieldChanged();
    void gameOver();

    void speedMsChanged();
    void darkThemeChanged();

private slots:
    void gameStep();

private:
    void initGame();
    void spawnFood();
    bool isSnake(const QPoint &p) const;
    QPoint wrap(const QPoint &p) const;
    int toCell(const QPoint &p) const;

    void loadSettings();
    void saveHighScore();
    void saveSpeed();
    void saveTheme();

private:
    const int m_rows = 20;
    const int m_cols = 20;

    QTimer m_timer;
    QVector<QPoint> m_snake;
    QPoint m_food;

    int m_dir = 0;
    int m_nextDir = 0;

    int m_score = 0;
    int m_highScore = 0;

    bool m_running = false;
    bool m_wrapWalls = true;

    int m_speedMs = 150;
    bool m_darkTheme = true;
};

#endif // GAMEENGINE_H
