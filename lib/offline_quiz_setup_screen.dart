import 'package:flutter/material.dart';
import 'models/game_mode.dart';
import 'offline_quiz_game_screen.dart';

class OfflineQuizSetupScreen extends StatefulWidget {
  const OfflineQuizSetupScreen({Key? key}) : super(key: key);

  @override
  State<OfflineQuizSetupScreen> createState() => _OfflineQuizSetupScreenState();
}

class _OfflineQuizSetupScreenState extends State<OfflineQuizSetupScreen> {
  final List<String> _playerNames = [];
  final TextEditingController _nameController = TextEditingController();
  bool _leaderPlaysAsPlayer = false;
  String _leaderName = 'Leader';
  int _numberOfQuestions = 5;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Quiz Setup'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: GestureDetector(
        onTap: () {
          // Dismiss keyboard when tapping outside of text fields
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.deepPurple, Colors.purple],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Setup Players',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add players who will participate in the quiz',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // Leader participation option
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _leaderPlaysAsPlayer,
                              onChanged: (value) {
                                setState(() {
                                  _leaderPlaysAsPlayer = value ?? false;
                                });
                              },
                              activeColor: Colors.deepPurple,
                            ),
                            const Expanded(
                              child: Text(
                                'Leader also plays as a participant',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        if (_leaderPlaysAsPlayer) ...[
                          const SizedBox(height: 12),
                          TextField(
                            decoration: const InputDecoration(
                              labelText: 'Leader Name',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _leaderName = value.isNotEmpty ? value : 'Leader';
                              });
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Question count selector
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Number of Questions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Questions: '),
                            const SizedBox(width: 12),
                            ...List.generate(10, (index) {
                              final count = (index + 1) * 5; // 5, 10, 15, 20, etc.
                              final isSelected = _numberOfQuestions == count;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _numberOfQuestions = count;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.deepPurple : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    count.toString(),
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.black87,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              );
                            }).take(6).toList(), // Show 5, 10, 15, 20, 25, 30
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Add player section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Player Name',
                              border: OutlineInputBorder(),
                            ),
                            onSubmitted: (_) => _addPlayer(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            // Dismiss keyboard when tapping outside of text fields
                            FocusScope.of(context).requestFocus(FocusNode());
                            _addPlayer();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                          ),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Players list
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Players (${_getTotalPlayerCount()})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView(
                              children: [
                                if (_leaderPlaysAsPlayer)
                                  _buildPlayerTile(_leaderName, true, () {}),
                                ..._playerNames.asMap().entries.map(
                                  (entry) => _buildPlayerTile(
                                    entry.value,
                                    false,
                                    () => _removePlayer(entry.key),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Start game button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _canStartGame() ? () {
                        // Dismiss keyboard when tapping outside of text fields
                        FocusScope.of(context).requestFocus(FocusNode());
                        _startGame();
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Start Quiz',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerTile(String name, bool isLeader, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isLeader ? Colors.deepPurple.withValues(alpha:0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isLeader ? Icons.star : Icons.person,
            color: isLeader ? Colors.deepPurple : Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isLeader ? FontWeight.bold : FontWeight.normal,
                color: isLeader ? Colors.deepPurple : Colors.black87,
              ),
            ),
          ),
          if (!isLeader)
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.remove_circle, color: Colors.red),
            ),
        ],
      ),
    );
  }

  void _addPlayer() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty && !_playerNames.contains(name)) {
      setState(() {
        _playerNames.add(name);
        _nameController.clear();
      });
    }
  }

  void _removePlayer(int index) {
    setState(() {
      _playerNames.removeAt(index);
    });
  }

  int _getTotalPlayerCount() {
    return _playerNames.length + (_leaderPlaysAsPlayer ? 1 : 0);
  }

  bool _canStartGame() {
    return _getTotalPlayerCount() >= 1;
  }

  void _startGame() {
    final players = <Player>[];
    
    // Add leader as player if they want to participate
    if (_leaderPlaysAsPlayer) {
      players.add(Player(
        id: 'leader',
        name: _leaderName,
        type: PlayerType.leader,
        isRegistered: false,
      ));
    }
    
    // Add other players
    for (int i = 0; i < _playerNames.length; i++) {
      players.add(Player(
        id: 'player_$i',
        name: _playerNames[i],
        type: PlayerType.participant,
        isRegistered: false,
      ));
    }

    final gameSession = GameSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mode: GameMode.offline,
      leaderId: 'leader',
      players: players,
      createdAt: DateTime.now(),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => OfflineQuizGameScreen(
          gameSession: gameSession,
          numberOfQuestions: _numberOfQuestions,
        ),
      ),
    );
  }
}