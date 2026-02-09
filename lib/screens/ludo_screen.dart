import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

class LudoScreen extends StatefulWidget {
  const LudoScreen({super.key});

  @override
  State<LudoScreen> createState() => _LudoScreenState();
}

class _LudoScreenState extends State<LudoScreen> with SingleTickerProviderStateMixin {
  // Game State
  // 0: Red, 1: Green, 2: Yellow, 3: Blue
  int _currentTurn = 0; 
  int _diceResult = 0;
  int _consecutiveSixes = 0;
  bool _canRoll = true;
  bool _isRolling = false;
  final Random _random = Random();
  String _statusMessage = 'Red\'s Turn. Tap Dice!';

  // Player positions (4 players, 4 pieces each)
  List<List<int>> _positions = [
    [-1, -1, -1, -1], // Red
    [-1, -1, -1, -1], // Green
    [-1, -1, -1, -1], // Yellow
    [-1, -1, -1, -1], // Blue
  ];

  // Board configuration (same as before)
  final List<List<int>> _pathCoords = [
    [6,1], [6,2], [6,3], [6,4], [6,5],
    [5,6], [4,6], [3,6], [2,6], [1,6], [0,6],
    [0,7],
    [0,8], [1,8], [2,8], [3,8], [4,8], [5,8],
    [6,9], [6,10], [6,11], [6,12], [6,13], [6,14],
    [7,14],
    [8,14], [8,13], [8,12], [8,11], [8,10], [8,9],
    [9,8], [10,8], [11,8], [12,8], [13,8], [14,8],
    [14,7],
    [14,6], [13,6], [12,6], [11,6], [10,6], [9,6],
    [8,5], [8,4], [8,3], [8,2], [8,1], [8,0],
    [7,0],
    [6,0],
  ];

  final List<int> _startIndices = [0, 13, 26, 39];

  // Animation controller for dice rotation
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _rollDice() {
    if (!_canRoll || _isRolling) return;

    setState(() {
      _isRolling = true;
      _statusMessage = 'Rolling...';
    });

    _animationController.repeat();

    // Timer to simulate shuffling numbers
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!_isRolling) {
        timer.cancel();
        return;
      }
      setState(() {
        _diceResult = _random.nextInt(6) + 1;
      });
    });

    // Stop rolling after 1 second
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      _animationController.stop();
      setState(() {
        _isRolling = false;
        _canRoll = false;
        _diceResult = _random.nextInt(6) + 1; // Final result
        
        // Check for 3 consecutive 6s
        if (_diceResult == 6) {
          _consecutiveSixes++;
          if (_consecutiveSixes == 3) {
            _statusMessage = 'Three 6s! Turn Lost.';
            Future.delayed(const Duration(seconds: 2), _nextTurn);
            return;
          }
        } else {
             // If rolled non-6, the streak ends (logic wise it ends turn anyway after move, but good to reset)
             // _consecutiveSixes = 0; // Not strictly needed as nextTurn resets it
        }

        _statusMessage = 'Tap a valid piece to move';
        
        // Check if any move is possible
        if (!_hasValidMoves()) {
          _statusMessage = 'No valid moves. Skipping turn.';
          Future.delayed(const Duration(seconds: 1), _nextTurn);
        }
      });
    });
  }

  bool _hasValidMoves() {
    if (_diceResult == 6) {
      if (_positions[_currentTurn].contains(-1)) return true;
    }
    
    for (int pos in _positions[_currentTurn]) {
      if (pos != -1 && pos != 999) {
        if (pos >= 100) {
           if (pos + _diceResult <= 105) return true;
        } else {
           return true; 
        }
      }
    }
    return false;
  }

  void _handleTap(int playerIndex, int pieceIndex) {
    if (_canRoll || _currentTurn != playerIndex) return;

    int currentPos = _positions[playerIndex][pieceIndex];

    if (currentPos == -1) {
      if (_diceResult == 6) {
        setState(() {
          _positions[playerIndex][pieceIndex] = _startIndices[playerIndex];
          _statusMessage = 'Piece out!';
          _canRoll = true; 
        });
      }
      return;
    }

    if (currentPos != 999) {
      setState(() {
        // Simplified movement logic
        int newPos = currentPos + _diceResult;
        if (currentPos < 100 && newPos > 51) {
           newPos = newPos % 52;
        }
        _positions[playerIndex][pieceIndex] = newPos;
        _checkKill(playerIndex, newPos);

        if (_diceResult != 6) {
          _nextTurn();
        } else {
          _canRoll = true;
          _statusMessage = 'Rolled 6! Roll again.';
        }
      });
    }
  }

  void _checkKill(int moverPlayer, int destIndex) {
    List<int> safeSpots = [0, 8, 13, 21, 26, 34, 39, 47];
    if (safeSpots.contains(destIndex)) return;

    for (int p = 0; p < 4; p++) {
      if (p == moverPlayer) continue;
      for (int i = 0; i < 4; i++) {
        if (_positions[p][i] == destIndex) {
          _positions[p][i] = -1; 
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Captured ${getColorName(p)}'s piece!")));
        }
      }
    }
  }

  void _nextTurn() {
    setState(() {
      _currentTurn = (_currentTurn + 1) % 4;
      _diceResult = 0;
      _consecutiveSixes = 0;
      _canRoll = true;
      _statusMessage = "${getColorName(_currentTurn)}'s Turn";
    });
  }

  String getColorName(int index) {
    switch (index) {
      case 0: return 'Red';
      case 1: return 'Green';
      case 2: return 'Yellow';
      case 3: return 'Blue';
      default: return '';
    }
  }

  Color getPlayerColor(int index) {
    switch (index) {
      case 0: return Colors.red;
      case 1: return Colors.green;
      case 2: return Colors.amber;
      case 3: return Colors.blue;
      default: return Colors.grey;
    }
  }

  Widget _buildDice() {
    return GestureDetector(
      onTap: _rollDice,
      child: RotationTransition(
        turns: _animationController,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: getPlayerColor(_currentTurn), width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Center(
            child: _diceResult == 0
                ? Icon(Icons.casino, size: 40, color: getPlayerColor(_currentTurn))
                : Text(
                    '$_diceResult',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: getPlayerColor(_currentTurn),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ludo Real'),
        backgroundColor: getPlayerColor(_currentTurn),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Info Bar for Turn Status
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: getPlayerColor(_currentTurn).withOpacity(0.1),
            width: double.infinity,
            child: Text(
              _statusMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: getPlayerColor(_currentTurn),
              ),
            ),
          ),
          
          // Game Board
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(width: 1),
                    color: Colors.white,
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                  ),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 15,
                    ),
                    itemCount: 225,
                    itemBuilder: (context, index) {
                      int r = index ~/ 15;
                      int c = index % 15;
                      return _buildCell(r, c);
                    },
                  ),
                ),
              ),
            ),
          ),

          // Controls Area with Dice
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      const Text("Current Turn:", style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(
                        getColorName(_currentTurn), 
                        style: TextStyle(
                          fontSize: 22, 
                          fontWeight: FontWeight.bold, 
                          color: getPlayerColor(_currentTurn)
                        )
                      ),
                    ],
                  ),
                ),
                _buildDice(),
                Expanded(
                  child: Column(
                    children: [
                      const Text("Status:", style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(
                        _isRolling ? "Rolling..." : (_canRoll ? "Roll Dice" : "Move Piece"),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(int r, int c) {
    Color cellColor = Colors.white;
    Border? border = Border.all(color: Colors.grey.shade300, width: 0.5);

    // Bases
    if (r < 6 && c < 6) return _buildBaseCell(0, r, c); 
    if (r < 6 && c > 8) return _buildBaseCell(1, r, c); 
    if (r > 8 && c < 6) return _buildBaseCell(3, r, c); 
    if (r > 8 && c > 8) return _buildBaseCell(2, r, c); 

    // Center Home
    if (r >= 6 && r <= 8 && c >= 6 && c <= 8) {
      if (r==7 && c==7) return Container(color: Colors.grey); 
      return Container(decoration: BoxDecoration(color: _getTriangleColor(r,c)));
    }

    // Path Logic
    int pathIndex = -1;
    for (int i = 0; i < _pathCoords.length; i++) {
      if (_pathCoords[i][0] == r && _pathCoords[i][1] == c) {
         pathIndex = i;
         if (i == 0) cellColor = Colors.red.withOpacity(0.3);
         if (i == 13) cellColor = Colors.green.withOpacity(0.3);
         if (i == 26) cellColor = Colors.amber.withOpacity(0.3);
         if (i == 39) cellColor = Colors.blue.withOpacity(0.3);
         break;
      }
    }
    
    // Colored Home Paths
    if (r == 7 && c >= 1 && c <= 5) cellColor = Colors.red;
    if (c == 7 && r >= 1 && r <= 5) cellColor = Colors.green;
    if (r == 7 && c >= 9 && c <= 13) cellColor = Colors.amber;
    if (c == 7 && r >= 9 && r <= 13) cellColor = Colors.blue;

    List<Widget> pieces = [];
    if (pathIndex != -1) {
       for(int p=0; p<4; p++) {
         for(int i=0; i<4; i++) {
           if (_positions[p][i] == pathIndex) {
              pieces.add(_buildPieceMarker(p, i));
           }
         }
       }
    }

    return Container(
      decoration: BoxDecoration(
        color: cellColor,
        border: border,
      ),
      child: Stack(
         alignment: Alignment.center,
         children: pieces.isEmpty ? [] : [pieces.first],
      ),
    );
  }

  Color _getTriangleColor(int r, int c) {
     if (r==6 && c>=6 && c<=8) return Colors.green;
     if (r==8 && c>=6 && c<=8) return Colors.blue;
     if (c==6 && r>=6 && r<=8) return Colors.red;
     if (c==8 && r>=6 && r<=8) return Colors.amber;
     return Colors.white;
  }

  Widget _buildBaseCell(int playerIndex, int r, int c) {
    int nr = r > 8 ? r - 9 : r;
    int nc = c > 8 ? c - 9 : c;
    bool isPieceSpot = (nr == 1 || nr == 4) && (nc == 1 || nc == 4);
    
    Widget? pieceWidget;
    if (isPieceSpot) {
      int pIdx = -1;
      if (nr == 1 && nc == 1) pIdx = 0;
      if (nr == 1 && nc == 4) pIdx = 1;
      if (nr == 4 && nc == 1) pIdx = 2;
      if (nr == 4 && nc == 4) pIdx = 3;

      if (pIdx != -1 && _positions[playerIndex][pIdx] == -1) {
        pieceWidget = _buildPieceMarker(playerIndex, pIdx);
      }
    }

    return Container(
      color: getPlayerColor(playerIndex).withOpacity(0.15),
      child: isPieceSpot 
          ? Container(
              margin: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: pieceWidget != null ? Center(child: pieceWidget) : null,
            )
          : null,
    );
  }

  Widget _buildPieceMarker(int playerIndex, int pieceIndex) {
    bool isCurrentTurn = playerIndex == _currentTurn;
    bool isSelectable = isCurrentTurn && !_canRoll && _diceResult > 0;
    
    if (isSelectable) {
       if (_positions[playerIndex][pieceIndex] == -1 && _diceResult != 6) {
         isSelectable = false;
       }
    }

    return GestureDetector(
      onTap: () => _handleTap(playerIndex, pieceIndex),
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: getPlayerColor(playerIndex),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1.5),
          boxShadow: isSelectable ? [
            const BoxShadow(color: Colors.black, blurRadius: 4, spreadRadius: 1)
          ] : [],
        ),
        child: isSelectable ? const Center(child: Icon(Icons.stars, size: 12, color: Colors.white)) : null,
      ),
    );
  }
}
