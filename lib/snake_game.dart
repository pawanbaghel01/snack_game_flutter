import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:snack_game_flutter/controls.dart';
import 'package:snack_game_flutter/storage.dart';
import 'package:snack_game_flutter/snake_painter.dart';

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  static const int rows = 20;
  static const int cols = 20;
  static const int initialSpeedMs = 200;

  List<Point<int>> snake = [];
  late Point<int> food;
  Direction direction = Direction.right;
  Timer? timer;
  int speedMs = initialSpeedMs;
  bool running = false;
  bool gameOver = false;
  ControlMode controlMode = ControlMode.swipe;
  int score = 0;
  int highScore = 0;

  final Random _rnd = Random();
  final HighScoreStorage _storage = HighScoreStorage();

  void _setControlMode(ControlMode mode) {
    setState(() {
      controlMode = mode;
    });
  }

  void _setSpeedMs(int ms) {
    setState(() {
      speedMs = ms;
      if (running) {
        _stopTimer();
        _startTimer();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _startNewGame();
  }

  Future<void> _loadHighScore() async {
    final v = await _storage.readHighScore();
    setState(() => highScore = v);
  }

  Future<void> _saveHighScore() async {
    await _storage.writeHighScore(highScore);
  }

  void _startNewGame() {
    snake = [
      Point(cols ~/ 2 - 1, rows ~/ 2),
      Point(cols ~/ 2 - 2, rows ~/ 2),
      Point(cols ~/ 2 - 3, rows ~/ 2),
    ];
    direction = Direction.right;
    score = 0;
    speedMs = initialSpeedMs;
    _placeFood();
    _stopTimer();
    running = false;
    gameOver = false;
    setState(() {});
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        ControlMode tmpMode = controlMode;
        int tmpSpeed = speedMs;
        bool tmpSound = false;
        return StatefulBuilder(builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Control Mode'),
                  RadioListTile<ControlMode>(
                    title: const Text('Swipe'),
                    value: ControlMode.swipe,
                    groupValue: tmpMode,
                    onChanged: (v) => setSheetState(() => tmpMode = v ?? ControlMode.swipe),
                  ),
                  RadioListTile<ControlMode>(
                    title: const Text('Buttons (on-screen)'),
                    value: ControlMode.buttons,
                    groupValue: tmpMode,
                    onChanged: (v) => setSheetState(() => tmpMode = v ?? ControlMode.buttons),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [const Text('Speed'), const SizedBox(width: 12), Text('${tmpSpeed} ms')]),
                  Slider(
                    value: tmpSpeed.toDouble(),
                    min: 60,
                    max: 400,
                    divisions: 34,
                    onChanged: (v) => setSheetState(() => tmpSpeed = v.toInt()),
                  ),
                  const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          // Reset speed and new game from settings
                          _setSpeedMs(initialSpeedMs);
                        },
                        child: const Text('Reset Speed'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          _startNewGame();
                        },
                        child: const Text('New Game'),
                      ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      TextButton(
                         style: ElevatedButton.styleFrom(
                            side: const BorderSide(color: Color.fromARGB(255, 147, 195, 235), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                     
                      const SizedBox(width: 20),
                      ElevatedButton(
                         style: ElevatedButton.styleFrom(
                          side: const BorderSide(color: Colors.blue, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          // apply settings
                          _setControlMode(tmpMode);
                          _setSpeedMs(tmpSpeed);
                        },
                        child: const Text('Save'),
                      ),                    
                    ],
                  ),
                  SizedBox(height: 10,)
                ],
              ),
            ),
          );
        });
      },
    );
  }

  void _placeFood() {
    while (true) {
      final fx = _rnd.nextInt(cols);
      final fy = _rnd.nextInt(rows);
      final p = Point(fx, fy);
      if (!snake.contains(p)) {
        food = p;
        break;
      }
    }
  }

  void _startTimer() {
    timer = Timer.periodic(Duration(milliseconds: speedMs), (_) => _tick());
  }

  void _stopTimer() {
    timer?.cancel();
    timer = null;
  }

  void _toggleRunning() {
    setState(() {
      running = !running;
      if (running) {
        _startTimer();
      } else {
        _stopTimer();
      }
    });
  }

  void _tick() {
    setState(() {
      final head = snake.first;
      Point<int> newHead;
      switch (direction) {
        case Direction.up:
          newHead = Point(head.x, head.y - 1);
          break;
        case Direction.down:
          newHead = Point(head.x, head.y + 1);
          break;
        case Direction.left:
          newHead = Point(head.x - 1, head.y);
          break;
        case Direction.right:
          newHead = Point(head.x + 1, head.y);
          break;
      }

      // check wall collision -> game over
      if (newHead.x < 0 || newHead.x >= cols || newHead.y < 0 || newHead.y >= rows) {
        _gameOver();
        return;
      }

      // check self collision
      if (snake.contains(newHead)) {
        _gameOver();
        return;
      }

      snake.insert(0, newHead);

      if (newHead == food) {
        score += 1;
        if (score > highScore) {
          highScore = score;
          _saveHighScore();
        }
        // speed up a bit every 5 points
        if (score % 5 == 0 && speedMs > 60) {
          speedMs = (speedMs * 0.9).toInt();
          _stopTimer();
          _startTimer();
        }
        _placeFood();
      } else {
        snake.removeLast();
      }
    });
  }

  void _gameOver() {
    _stopTimer();
    running = false;
    gameOver = true;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Game Over'),
        content: Text('Score: $score\nHigh Score: $highScore'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _startNewGame();
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }

  void _changeDirection(Direction newDir) {
    // prevent reversing
    if ((direction == Direction.left && newDir == Direction.right) ||
        (direction == Direction.right && newDir == Direction.left) ||
        (direction == Direction.up && newDir == Direction.down) ||
        (direction == Direction.down && newDir == Direction.up)) {
      return;
    }
    setState(() {
      direction = newDir;
    });
  }

  Offset _dragStart = Offset.zero;

  void _handleDragStart(DragStartDetails details) {
    _dragStart = details.localPosition;
  }


  void _handleDragUpdate(DragUpdateDetails details, Size size) {
    final delta = details.localPosition - _dragStart;
    if (delta.distance < 12) return;
    if (delta.dx.abs() > delta.dy.abs()) {
      if (delta.dx > 0) {
        _changeDirection(Direction.right);
      } else {
        _changeDirection(Direction.left);
      }
    } else {
      if (delta.dy > 0) {
        _changeDirection(Direction.down);
      } else {
        _changeDirection(Direction.up);
      }
    }
    _dragStart = details.localPosition;
  }

  Widget _dirButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 56,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        child: Icon(icon),
      ),
    );
  }
  // D-pad moved to `DPad` widget in `controls.dart`.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Snake'),
        centerTitle: true,
        actions: [
          Center(child: Padding(padding: EdgeInsets.only(right: 12), child: Text('Score: $score'))),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // board expands to fill available space
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                final squareSize = min(constraints.maxWidth / cols, constraints.maxHeight / rows);
                final boardWidth = squareSize * cols;
                final boardHeight = squareSize * rows;

                return Center(
                  child: SizedBox(
                    width: boardWidth,
                    height: boardHeight,
                    child: GestureDetector(
                      onTap: () {
                        if (gameOver) {
                          _startNewGame();
                          setState(() {
                            running = true;
                            _startTimer();
                          });
                        } else {
                          _toggleRunning();
                        }
                      },
                      onPanStart: _handleDragStart,
                      onPanUpdate: (d) {
                        if (controlMode == ControlMode.swipe) {
                          _handleDragUpdate(d, Size(boardWidth, boardHeight));
                        }
                      },
                      child: CustomPaint(
                        painter: SnakePainter(
                          snake: snake,
                          food: food,
                          rows: rows,
                          cols: cols,
                          squareSize: squareSize,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 8),
            // NOTE: control mode, speed and other settings moved to Settings (top-right)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: Text(
                running
                    ? 'Tap board to pause'
                    : (gameOver
                        ? 'Game Over — Tap board to restart'
                        : (controlMode == ControlMode.swipe ? 'Tap board to start — Swipe to move' : 'Tap board to start — Use on-screen buttons')),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
            ),
            const SizedBox(height: 8),
            Text('High Score: $highScore'),
            const SizedBox(height: 8),

            // conditional controls
            Padding(
  padding: const EdgeInsets.only(bottom: 12.0),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [

      // 🔒 FIXED SLOT FOR PLAY / PAUSE
      SizedBox(
        width: 160,
        height: 48,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeInOut,
          switchOutCurve: Curves.easeInOut,
          child: ElevatedButton.icon(
            key: ValueKey(running),
            onPressed: () {
              if (gameOver) {
                _startNewGame();
                setState(() {
                  running = true;
                  gameOver = false;
                  _startTimer();
                });
              } else {
                _toggleRunning();
              }
            },
            icon: Icon(running ? Icons.pause : Icons.play_arrow),
            label: Text(running ? 'Pause' : 'Play'),
          ),
        ),
      ),

      const SizedBox(height: 8),

      // 🎮 D-PAD (POSITION NEVER CHANGES)
      if (controlMode == ControlMode.buttons)
        DPad(onDirection: _changeDirection),
    ],
  ),
),

          ],
        ),
      ),
    );
  }

}
