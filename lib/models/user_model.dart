// lib/models/user_model.dart
import 'dart:convert';

class UserModel {
  final String name;
  final String email;
  final String password;
  final DateTime createdAt;

  UserModel({
    required this.name,
    required this.email,
    required this.password,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'password': password,
    'createdAt': createdAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    name: json['name'],
    email: json['email'],
    password: json['password'],
    createdAt: DateTime.parse(json['createdAt']),
  );

  static String encodeList(List<UserModel> users) =>
      jsonEncode(users.map((u) => u.toJson()).toList());

  static List<UserModel> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list.map((e) => UserModel.fromJson(e)).toList();
  }
}
