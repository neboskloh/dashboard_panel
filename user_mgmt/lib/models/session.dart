class Session {
  //late final String username;
  final String username;
  //late final String sessionID;
  final String sessionID;
  final String role;
  final DateTime startTime;
  final DateTime lastSeen;
  
  Session({
    required this.username, 
    required this.sessionID, 
    required this.role,
    required this.startTime,
    required this.lastSeen,
    });

  factory Session.fromJson(Map<String, dynamic> json){
    return Session(
      username: json['username'] as String, 
      sessionID: json['session_id'] as String,
      role: json['role'] as String,
      // Parse ISO 8601 strings into DateTime objects
      startTime: DateTime.parse(json['start_seen'] as String),
      lastSeen: DateTime.parse(json['last_seen'] as String),
    );
  }
}