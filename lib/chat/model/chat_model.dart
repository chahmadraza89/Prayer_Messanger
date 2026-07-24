
import 'dart:convert';

class ChatScreenModel {
   final String userId;
  final String email;
  final String userName;
  ChatScreenModel({
    required this.userId,
    required this.email,
    required this.userName,
  });

  ChatScreenModel copyWith({
    String? userId,
    String? email,
    String? userName,
  }) {
    return ChatScreenModel(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'email': email,
      'userName': userName,
    };
  }

  factory ChatScreenModel.fromMap(Map<String, dynamic> map) {
    return ChatScreenModel(
      userId: map['userId'] as String,
      email: map['email'] as String,
      userName: map['userName'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory ChatScreenModel.fromJson(String source) => ChatScreenModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'ChatModel(userId: $userId, email: $email, userName: $userName)';

  @override
  bool operator ==(covariant ChatScreenModel other) {
    if (identical(this, other)) return true;
  
    return 
      other.userId == userId &&
      other.email == email &&
      other.userName == userName;
  }

  @override
  int get hashCode => userId.hashCode ^ email.hashCode ^ userName.hashCode;
}
