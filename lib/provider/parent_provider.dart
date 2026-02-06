import 'package:flutter/material.dart';

class ParentProvider with ChangeNotifier {
  String? type;
  Parent? parent;
  List<Child> children = [];

  void setParent(String type, Map<String, dynamic> parentInfo) {
    this.type = type;
    parent = Parent.fromJson(parentInfo['parent']);
    children = (parentInfo['children'] as List)
        .map((child) => Child.fromJson(child))
        .toList();
    notifyListeners();
  }

  void clearParent() {
    type = null;
    parent = null;
    children = [];
    notifyListeners();
  }
}

class Parent {
  final int id;
  final String name;
  final String contact;
  final String address;
  final String relationWithStudent;
  final int userId;
  final String? email;
  final String username;
  final String session;
  final int week;
  final String notice;

  Parent({
    required this.id,
    required this.name,
    required this.contact,
    required this.address,
    required this.relationWithStudent,
    required this.userId,
    required this.email,
    required this.username,
    required this.session,
    required this.week,
    required this.notice,
  });

  factory Parent.fromJson(Map<String, dynamic> json) {
    return Parent(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      contact: json['contact'] ?? '',
      address: json['address'] ?? '',
      relationWithStudent: json['relation_with_student'] ?? '',
      userId: json['user_id'] ?? '',
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      session: json['Session'] ?? '',
      week: json['week'] ?? '',
      notice: json['notice'] ?? '',
    );
  }
}

class Child {
  final int id;
  final String name;
  final String regno;
  final String image;
  final String? section;

  Child({
    required this.id,
    required this.name,
    required this.regno,
    required this.image,
    this.section,
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'],
      name: json['name'],
      regno: json['regno'] ?? '',
      image: json['image'] ?? '',
      section: json['section'] ?? '',
    );
  }
}
