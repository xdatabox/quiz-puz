enum GameMode {
  offline,
  online,
}

enum PlayerType {
  leader,
  participant,
}

class GameSession {
  final String id;
  final GameMode mode;
  final String leaderId;
  final List<Player> players;
  final DateTime createdAt;
  final bool isActive;

  GameSession({
    required this.id,
    required this.mode,
    required this.leaderId,
    required this.players,
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mode': mode.name,
      'leaderId': leaderId,
      'players': players.map((p) => p.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      id: json['id'],
      mode: GameMode.values.firstWhere((e) => e.name == json['mode']),
      leaderId: json['leaderId'],
      players: (json['players'] as List).map((p) => Player.fromJson(p)).toList(),
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] ?? true,
    );
  }
}

class Player {
  final String id;
  final String name;
  final PlayerType type;
  final bool isRegistered;
  final Map<String, dynamic> answers;
  final int score;

  Player({
    required this.id,
    required this.name,
    required this.type,
    this.isRegistered = false,
    this.answers = const {},
    this.score = 0,
  });

  Player copyWith({
    String? id,
    String? name,
    PlayerType? type,
    bool? isRegistered,
    Map<String, dynamic>? answers,
    int? score,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isRegistered: isRegistered ?? this.isRegistered,
      answers: answers ?? this.answers,
      score: score ?? this.score,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'isRegistered': isRegistered,
      'answers': answers,
      'score': score,
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      name: json['name'],
      type: PlayerType.values.firstWhere((e) => e.name == json['type']),
      isRegistered: json['isRegistered'] ?? false,
      answers: Map<String, dynamic>.from(json['answers'] ?? {}),
      score: json['score'] ?? 0,
    );
  }
}