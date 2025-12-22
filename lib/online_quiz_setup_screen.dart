import 'package:flutter/material.dart';

class OnlineQuizSetupScreen extends StatefulWidget {
  const OnlineQuizSetupScreen({Key? key}) : super(key: key);

  @override
  State<OnlineQuizSetupScreen> createState() => _OnlineQuizSetupScreenState();
}

class _OnlineQuizSetupScreenState extends State<OnlineQuizSetupScreen> {
  final TextEditingController _gameNameController = TextEditingController();
  final TextEditingController _inviteCodeController = TextEditingController();
  bool _isCreatingGame = true;
  bool _allowTeams = false;
  bool _enableChat = true;
  bool _enableAudio = false;

  @override
  void dispose() {
    _gameNameController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Quiz Setup'),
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
                children: [
                  // Mode selection tabs
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isCreatingGame = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: _isCreatingGame ? Colors.deepPurple : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Create Game',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _isCreatingGame ? Colors.white : Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isCreatingGame = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: !_isCreatingGame ? Colors.deepPurple : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Join Game',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: !_isCreatingGame ? Colors.white : Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  Expanded(
                    child: _isCreatingGame ? _buildCreateGameForm() : _buildJoinGameForm(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCreateGameForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Create New Game',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Set up a new online quiz game',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 30),

        // Game name input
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
                'Game Name',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _gameNameController,
                decoration: const InputDecoration(
                  hintText: 'Enter game name',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Game options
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
                'Game Options',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              _buildOptionTile(
                'Allow Teams',
                'Players can form teams and play together',
                _allowTeams,
                (value) => setState(() => _allowTeams = value),
              ),
              
              _buildOptionTile(
                'Enable Chat',
                'Players can chat during the game',
                _enableChat,
                (value) => setState(() => _enableChat = value),
              ),
              
              _buildOptionTile(
                'Enable Audio Conference',
                'Voice chat for team communication',
                _enableAudio,
                (value) => setState(() => _enableAudio = value),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Create game button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _canCreateGame() ? () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              _createGame();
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
              'Create Game',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJoinGameForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Join Existing Game',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter the game code to join',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 30),

        // Invite code input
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
                'Game Code',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _inviteCodeController,
                decoration: const InputDecoration(
                  hintText: 'Enter 6-digit game code',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.characters,
                maxLength: 6,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Recent games (placeholder)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent Games',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'No recent games found',
                style: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Join game button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _canJoinGame() ? () {
              // Dismiss keyboard when tapping outside of text fields
              FocusScope.of(context).requestFocus(FocusNode());
              _joinGame();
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
              'Join Game',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.deepPurple,
          ),
        ],
      ),
    );
  }

  bool _canCreateGame() {
    return _gameNameController.text.trim().isNotEmpty;
  }

  bool _canJoinGame() {
    return _inviteCodeController.text.trim().length == 6;
  }

  void _createGame() {
    //   Implement online game creation
    // This would involve:
    // 1. Creating a game session on the server
    // 2. Generating an invite code
    // 3. Setting up real-time synchronization
    // 4. Navigating to the lobby screen
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Online mode coming soon! This feature requires server implementation.'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _joinGame() {
    //   Implement joining online game
    // This would involve:
    // 1. Validating the invite code
    // 2. Joining the game session
    // 3. Setting up real-time synchronization
    // 4. Navigating to the waiting room
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Online mode coming soon! This feature requires server implementation.'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}