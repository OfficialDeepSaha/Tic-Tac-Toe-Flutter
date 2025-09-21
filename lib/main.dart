import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const TicTacToeGame(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TicTacToeGame extends StatefulWidget {
  const TicTacToeGame({super.key});

  @override
  State<TicTacToeGame> createState() => _TicTacToeGameState();
}

class _TicTacToeGameState extends State<TicTacToeGame>
    with TickerProviderStateMixin {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String winner = '';
  bool gameOver = false;
  List<int> winningCells = [];
  late AnimationController _pulseController;
  late AnimationController _scaleController;
  late AnimationController _celebrationController;
  late AnimationController _confettiController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _celebrationAnimation;
  late Animation<double> _confettiAnimation;
  int xWins = 0;
  int oWins = 0;
  int draws = 0;
  int currentStreak = 0;
  int bestStreak = 0;
  String lastWinner = '';
  bool isAIMode = false;
  bool soundEnabled = true;
  int currentTheme = 0;
  List<String> themeNames = ['Cosmic', 'Ocean', 'Sunset', 'Forest'];
  List<List<Color>> themeColors = [
    [Color(0xFF667eea), Color(0xFF764ba2)], // Cosmic
    [Color(0xFF2196F3), Color(0xFF21CBF3)], // Ocean
    [Color(0xFFFF6B6B), Color(0xFFFFE66D)], // Sunset
    [Color(0xFF56ab2f), Color(0xFFa8e6cf)], // Forest
  ];
  List<ConfettiParticle> confettiParticles = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _confettiController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _celebrationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
    _confettiAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _confettiController, curve: Curves.easeOut),
    );
    _initializeConfetti();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scaleController.dispose();
    _celebrationController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void makeMove(int index) {
    if (board[index] == '' && !gameOver) {
      setState(() {
        board[index] = currentPlayer;
      });

      _scaleController.reset();
      _scaleController.forward();
      _playSound();
      _triggerHaptic();

      checkWinner();
      if (!gameOver) {
        currentPlayer = currentPlayer == 'X' ? 'O' : 'X';

        // AI move after human move
        if (isAIMode && currentPlayer == 'O' && !gameOver) {
          Timer(const Duration(milliseconds: 500), () {
            _makeAIMove();
          });
        }
      }
    }
  }

  void _makeAIMove() {
    if (gameOver) return;

    int bestMove = _getBestMove();
    if (bestMove != -1) {
      setState(() {
        board[bestMove] = 'O';
      });

      _scaleController.reset();
      _scaleController.forward();
      _playSound();
      _triggerHaptic();

      checkWinner();
      if (!gameOver) {
        currentPlayer = 'X';
      }
    }
  }

  int _getBestMove() {
    // Try to win
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'O';
        if (_checkWinForPlayer('O')) {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }

    // Block player from winning
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') {
        board[i] = 'X';
        if (_checkWinForPlayer('X')) {
          board[i] = '';
          return i;
        }
        board[i] = '';
      }
    }

    // Take center if available
    if (board[4] == '') return 4;

    // Take corners
    List<int> corners = [0, 2, 6, 8];
    corners.shuffle();
    for (int corner in corners) {
      if (board[corner] == '') return corner;
    }

    // Take any available spot
    List<int> available = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') available.add(i);
    }
    if (available.isNotEmpty) {
      return available[math.Random().nextInt(available.length)];
    }

    return -1;
  }

  bool _checkWinForPlayer(String player) {
    List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (List<int> pattern in winPatterns) {
      if (board[pattern[0]] == player &&
          board[pattern[1]] == player &&
          board[pattern[2]] == player) {
        return true;
      }
    }
    return false;
  }

  void _playSound() {
    if (soundEnabled && !kIsWeb) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  void _triggerHaptic() {
    if (!kIsWeb) {
      HapticFeedback.lightImpact();
    }
  }

  void _playWinSound() {
    if (soundEnabled && !kIsWeb) {
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
    }
  }

  void _initializeConfetti() {
    confettiParticles.clear();
    for (int i = 0; i < 50; i++) {
      confettiParticles.add(ConfettiParticle());
    }
  }

  void checkWinner() {
    List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (List<int> pattern in winPatterns) {
      if (board[pattern[0]] != '' &&
          board[pattern[0]] == board[pattern[1]] &&
          board[pattern[1]] == board[pattern[2]]) {
        setState(() {
          winner = board[pattern[0]];
          gameOver = true;
          winningCells = pattern;
          if (winner == 'X') {
            xWins++;
            if (lastWinner == 'X') {
              currentStreak++;
            } else {
              currentStreak = 1;
            }
          } else {
            oWins++;
            if (lastWinner == 'O') {
              currentStreak++;
            } else {
              currentStreak = 1;
            }
          }
          lastWinner = winner;
          if (currentStreak > bestStreak) {
            bestStreak = currentStreak;
          }
        });
        _playWinSound();
        _pulseController.repeat(reverse: true);
        _celebrationController.forward();
        _confettiController.forward();

        // Auto-hide celebration animation after 6 seconds
        Timer(const Duration(seconds: 6), () {
          if (mounted) {
            setState(() {
              // gameOver = false; - This line is already commented out, which is correct
              gameOver = false;
              winner = ''; // Still clear the winner message
              winningCells = []; // Still clear the winning cells highlight
            });
            _celebrationController.reset();
            _confettiController.reset();
            _pulseController.stop();
            _pulseController.reset();
          }
        });
        return;
      }
    }

    if (!board.contains('')) {
      setState(() {
        winner = 'Draw';
        gameOver = true;
        draws++;
        currentStreak = 0;
        lastWinner = '';
      });
    }
  }

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      winner = '';
      gameOver = false;
      winningCells = [];
    });
    _pulseController.stop();
    _pulseController.reset();
    _celebrationController.reset();
    _confettiController.reset();
    _initializeConfetti();
  }

  void resetStats() {
    setState(() {
      xWins = 0;
      oWins = 0;
      draws = 0;
      currentStreak = 0;
      bestStreak = 0;
      lastWinner = '';
    });
  }

  void toggleAIMode() {
    setState(() {
      isAIMode = !isAIMode;
    });
    resetGame();
  }

  void switchTheme() {
    setState(() {
      currentTheme = (currentTheme + 1) % themeNames.length;
    });
  }

  void toggleSound() {
    setState(() {
      soundEnabled = !soundEnabled;
    });
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          const Text(
            '🔥 STREAK',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$currentStreak',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Best: $bestStreak',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButtons() {
    return Row(
      children: [
        GestureDetector(
          onTap: toggleSound,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              soundEnabled ? Icons.volume_up : Icons.volume_off,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            isAIMode ? '🤖 AI' : '👥 PvP',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Color getCellColor(int index) {
    if (winningCells.contains(index)) {
      return Colors.green.withOpacity(0.3);
    }
    return Colors.grey.withOpacity(0.1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
              Color(0xFFf093fb),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main content
              _buildMainContent(),
              // Confetti overlay
              if (gameOver && winner != 'Draw')
                AnimatedBuilder(
                  animation: _confettiAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: ConfettiPainter(
                        particles: confettiParticles,
                        animation: _confettiAnimation.value,
                      ),
                      size: Size.infinite,
                    );
                  },
                ),
              // Celebration overlay
              if (gameOver && winner != 'Draw')
                AnimatedBuilder(
                  animation: _celebrationAnimation,
                  builder: (context, child) {
                    return Center(
                      child: Transform.scale(
                        scale: _celebrationAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.celebration,
                                size: 60,
                                color: winner == 'X'
                                    ? Colors.blue[700]
                                    : Colors.red[700],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '🎉 Player $winner Wins! 🎉',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: winner == 'X'
                                      ? Colors.blue[700]
                                      : Colors.red[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: themeColors[currentTheme],
        ),
      ),
      child: Padding(
        // padding: const EdgeInsets.all(20.0),
        padding: const EdgeInsets.fromLTRB(
            8.0, 20.0, 8.0, 20.0), // Much less left/right padding

        child: Column(
          children: [
            // Modern App Title
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: const Text(
                'TIC TAC TOE',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 3,
                  shadows: [
                    Shadow(
                      offset: Offset(2, 2),
                      blurRadius: 4,
                      color: Colors.black26,
                    ),
                  ],
                ),
              ),
            ),
            // Modern Score Board with Glassmorphism
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildScoreCard(isAIMode ? 'You (X)' : 'X WINS', xWins,
                      Colors.blue[300]!),
                  _buildScoreCard('DRAWS', draws, Colors.grey[300]!),
                  _buildScoreCard(
                      isAIMode ? 'AI (O)' : 'O WINS', oWins, Colors.red[300]!),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Streak and controls row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStreakCard(),
                _buildControlButtons(),
              ],
            ),
            const SizedBox(height: 20),

            // Modern Current Player Display
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gameOver
                      ? (winner == 'Draw'
                          ? [Colors.grey[400]!, Colors.grey[600]!]
                          : (winner == 'X'
                              ? [Colors.blue[400]!, Colors.blue[600]!]
                              : [Colors.red[400]!, Colors.red[600]!]))
                      : (currentPlayer == 'X'
                          ? [Colors.blue[400]!, Colors.blue[600]!]
                          : [Colors.red[400]!, Colors.red[600]!]),
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Text(
                gameOver
                    ? (winner == 'Draw'
                        ? '🤝 It\'s a Draw! 🤝'
                        : '🏆 Player $winner Wins! 🏆')
                    : isAIMode && currentPlayer == 'O'
                        ? '🤖 AI is thinking...'
                        : '🎮 Player $currentPlayer\'s Turn',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(1, 1),
                      blurRadius: 2,
                      color: Colors.black26,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Expanded(
            //   child: Center(
            //     child: AspectRatio(
            //       aspectRatio: 0.88,
            //       child: AnimatedBuilder(
            //         animation: _pulseAnimation,
            //         builder: (context, child) {
            //           return Transform.scale(
            //             scale: gameOver && winner != 'Draw'
            //                 ? _pulseAnimation.value
            //                 : 1.0,
            //             child: Container(
            //               width: MediaQuery.of(context).size.width *
            //                   0.95, // ⬅ make panel wider
            //               height: MediaQuery.of(context).size.width *
            //                   1.05, // ⬅ make panel taller
            //               margin: const EdgeInsets.symmetric(horizontal: 4),
            //               decoration: BoxDecoration(
            //                 color: Colors.white.withOpacity(0.15),
            //                 borderRadius: BorderRadius.circular(
            //                     24), // Slightly bigger curve
            //                 border: Border.all(
            //                   color: Colors.white.withOpacity(0.3),
            //                   width: 2,
            //                 ),
            //                 boxShadow: [
            //                   BoxShadow(
            //                     color: Colors.black.withOpacity(0.25),
            //                     blurRadius:
            //                         30, // More prominent shadow for bigger panel
            //                     spreadRadius: 2,
            //                   ),
            //                 ],
            //               ),
            //               child: GridView.builder(
            //                 padding: const EdgeInsets.all(8),
            //                 gridDelegate:
            //                     const SliverGridDelegateWithFixedCrossAxisCount(
            //                   crossAxisCount: 3,
            //                   crossAxisSpacing: 6,
            //                   mainAxisSpacing: 6,
            //                   childAspectRatio: 1.0,
            //                 ),
            //                 itemCount: 9,
            //                 itemBuilder: (context, index) {
            //                   return AnimatedBuilder(
            //                     animation: _scaleAnimation,
            //                     builder: (context, child) {
            //                       return GestureDetector(
            //                         onTap: () => makeMove(index),
            //                         child: AnimatedContainer(
            //                           duration:
            //                               const Duration(milliseconds: 200),
            //                           decoration: BoxDecoration(
            //                             gradient: LinearGradient(
            //                               begin: Alignment.topLeft,
            //                               end: Alignment.bottomRight,
            //                               colors: winningCells.contains(index)
            //                                   ? [
            //                                       Colors.green[300]!,
            //                                       Colors.green[500]!
            //                                     ]
            //                                   : [
            //                                       Colors.white.withOpacity(0.8),
            //                                       Colors.white.withOpacity(0.6)
            //                                     ],
            //                             ),
            //                             borderRadius: BorderRadius.circular(20),
            //                             border: Border.all(
            //                               color: winningCells.contains(index)
            //                                   ? Colors.green[400]!
            //                                   : Colors.white.withOpacity(0.4),
            //                               width: 2,
            //                             ),
            //                             boxShadow: [
            //                               BoxShadow(
            //                                 color:
            //                                     Colors.black.withOpacity(0.12),
            //                                 blurRadius: 12,
            //                                 offset: const Offset(0, 5),
            //                               ),
            //                             ],
            //                           ),
            //                           child: Center(
            //                             child: Transform.scale(
            //                               scale: board[index].isNotEmpty
            //                                   ? _scaleAnimation.value
            //                                   : 1.0,
            //                               child: Text(
            //                                 board[index],
            //                                 textAlign: TextAlign.center,
            //                                 style: TextStyle(
            //                                   fontSize: 48,
            //                                   fontWeight: FontWeight.w900,
            //                                   color: board[index] == 'X'
            //                                       ? Colors.blue[700]
            //                                       : Colors.red[700],
            //                                   height: 1.0,
            //                                   letterSpacing: 0,
            //                                   shadows: [
            //                                     Shadow(
            //                                       offset: const Offset(2, 2),
            //                                       blurRadius: 4,
            //                                       color: Colors.black
            //                                           .withOpacity(0.3),
            //                                     ),
            //                                   ],
            //                                 ),
            //                               ),
            //                             ),
            //                           ),
            //                         ),
            //                       );
            //                     },
            //                   );
            //                 },
            //               ),
            //             ),
            //           );
            //         },
            //       ),
            //     ),
            //   ),
            // ),

            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 0.95, // Adjusted aspect ratio for bigger grid
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: gameOver && winner != 'Draw'
                            ? _pulseAnimation.value
                            : 1.0,
                        child: Container(
                          width: MediaQuery.of(context).size.width *
                              0.95, // Adjusted to fill more horizontal space
                          height: MediaQuery.of(context).size.width *
                              0.95, // Making it square for better proportions
                          margin: const EdgeInsets.symmetric(
                              horizontal:
                                  0), // No horizontal margin to maximize space
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(
                                28), // ⬅️ Slightly bigger corner radius
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius:
                                    35, // ⬅️ Increased shadow for bigger panel
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: GridView.builder(
                            padding: const EdgeInsets.all(
                                12), // ⬅️ Increased padding inside grid
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing:
                                  8, // ⬅️ Increased spacing between cells
                              mainAxisSpacing:
                                  8, // ⬅️ Increased spacing between cells
                              childAspectRatio: 1.0,
                            ),
                            itemCount: 9,
                            itemBuilder: (context, index) {
                              return AnimatedBuilder(
                                animation: _scaleAnimation,
                                builder: (context, child) {
                                  return GestureDetector(
                                    onTap: () => makeMove(index),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: winningCells.contains(index)
                                              ? [
                                                  Colors.green[300]!,
                                                  Colors.green[500]!
                                                ]
                                              : [
                                                  Colors.white.withOpacity(0.8),
                                                  Colors.white.withOpacity(0.6)
                                                ],
                                        ),
                                        borderRadius: BorderRadius.circular(
                                            24), // ⬅️ Increased corner radius for bigger cells
                                        border: Border.all(
                                          color: winningCells.contains(index)
                                              ? Colors.green[400]!
                                              : Colors.white.withOpacity(0.4),
                                          width: 3, // ⬅️ Increased border width
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.15),
                                            blurRadius:
                                                15, // ⬅️ Increased shadow blur
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Transform.scale(
                                          scale: board[index].isNotEmpty
                                              ? _scaleAnimation.value
                                              : 1.0,
                                          child: Text(
                                            board[index],
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize:
                                                  48, // ⬅️ INCREASED from 48 to 64 for bigger X and O
                                              fontWeight: FontWeight.w900,
                                              color: board[index] == 'X'
                                                  ? Colors.blue[700]
                                                  : Colors.red[700],
                                              height: 1.0,
                                              letterSpacing: 0,
                                              shadows: [
                                                Shadow(
                                                  offset: const Offset(3,
                                                      3), // ⬅️ Increased shadow offset
                                                  blurRadius:
                                                      6, // ⬅️ Increased shadow blur
                                                  color: Colors.black
                                                      .withOpacity(0.3),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Modern Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildModernButton(
                  onPressed: resetGame,
                  icon: Icons.refresh_rounded,
                  label: 'New Game',
                  gradient: [Colors.green[400]!, Colors.green[600]!],
                ),
                _buildModernButton(
                  onPressed: () {
                    setState(() {
                      isAIMode = !isAIMode;
                    });
                    resetGame();
                  },
                  icon: isAIMode ? Icons.people : Icons.smart_toy,
                  label: isAIMode ? 'vs Human' : 'vs AI',
                  gradient: [Colors.purple[400]!, Colors.purple[600]!],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildModernButton(
                  onPressed: resetStats,
                  icon: Icons.clear_all_rounded,
                  label: 'Reset Stats',
                  gradient: [Colors.orange[400]!, Colors.orange[600]!],
                ),
                _buildModernButton(
                  onPressed: () {
                    setState(() {
                      currentTheme = (currentTheme + 1) % themeNames.length;
                    });
                  },
                  icon: Icons.palette,
                  label: themeNames[currentTheme],
                  gradient: [Colors.pink[400]!, Colors.pink[600]!],
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard(String title, int score, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white.withOpacity(0.9),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: color,
              width: 2,
            ),
          ),
          child: Text(
            '$score',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
              shadows: [
                Shadow(
                  offset: const Offset(1, 1),
                  blurRadius: 2,
                  color: Colors.black.withOpacity(0.3),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModernButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required List<Color> gradient,
  }) {
    return Container(
      width: 150, // Fixed width for all buttons
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: gradient[1].withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center, // Center content
              mainAxisSize: MainAxisSize.max, // Take full width
              children: [
                Icon(icon, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConfettiParticle {
  late double x;
  late double y;
  late double vx;
  late double vy;
  late Color color;
  late double size;
  late double rotation;
  late double rotationSpeed;

  ConfettiParticle() {
    reset();
  }

  void reset() {
    x = math.Random().nextDouble();
    y = -0.1;
    vx = (math.Random().nextDouble() - 0.5) * 0.02;
    vy = math.Random().nextDouble() * 0.02 + 0.01;
    color = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange
    ][math.Random().nextInt(6)];
    size = math.Random().nextDouble() * 8 + 4;
    rotation = math.Random().nextDouble() * 2 * math.pi;
    rotationSpeed = (math.Random().nextDouble() - 0.5) * 0.2;
  }

  void update() {
    x += vx;
    y += vy;
    rotation += rotationSpeed;
    vy += 0.0005; // gravity

    if (y > 1.2) {
      reset();
    }
  }
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double animation;

  ConfettiPainter({required this.particles, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      particle.update();

      final paint = Paint()
        ..color = particle.color.withOpacity(animation * 0.8)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(
        particle.x * size.width,
        particle.y * size.height,
      );
      canvas.rotate(particle.rotation);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.size,
            height: particle.size,
          ),
          const Radius.circular(2),
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
