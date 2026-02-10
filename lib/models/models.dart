import 'package:flutter/material.dart';

// User Model
class User {
  final int? id;
  final String name;
  final String role;
  final String email;
  final String phone;
  final String flatNo;

  User({this.id, required this.name, required this.role, required this.email, required this.phone, required this.flatNo});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'email': email,
      'phone': phone,
      'flat_no': flatNo,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      role: map['role'],
      email: map['email'],
      phone: map['phone'],
      flatNo: map['flat_no'],
    );
  }
}

class Event {
  final int? id;
  final String title;
  final String description;
  final String date;
  final String location;

  Event({this.id, required this.title, required this.description, required this.date, required this.location});
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'location': location
    };
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: map['date'],
      location: map['location'],
    );
  }
}

class Notice {
  final int? id;
  final String title;
  final String content;
  final String date;
  final String priority;

  Notice({this.id, required this.title, required this.content, required this.date, required this.priority});
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date,
      'priority': priority
    };
  }

  factory Notice.fromMap(Map<String, dynamic> map) {
    return Notice(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      date: map['date'],
      priority: map['priority'],
    );
  }
}

class Staff {
  final int? id;
  final String name;
  final String role;
  final String phone;
  final bool isInside;

  Staff({this.id, required this.name, required this.role, required this.phone, required this.isInside});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'is_inside': isInside ? 1 : 0
    };
  }

  factory Staff.fromMap(Map<String, dynamic> map) {
    return Staff(
      id: map['id'],
      name: map['name'],
      role: map['role'],
      phone: map['phone'],
      isInside: map['is_inside'] == 1,
    );
  }
}

class Maintenance {
  final int? id;
  final String title;
  final String description;
  final int amount;
  final String dueDate;
  final String status;
  final int userId;

  Maintenance({
    this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'amount': amount,
      'due_date': dueDate,
      'status': status,
      'user_id': userId,
    };
  }

  factory Maintenance.fromMap(Map<String, dynamic> map) {
    return Maintenance(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      amount: map['amount'],
      dueDate: map['due_date'],
      status: map['status'],
      userId: map['user_id'],
    );
  }
}

class EntryLog {
  final int? id;
  final String type;
  final int? referenceId;
  final String? name;
  final String entryTime;
  final String? exitTime;

  EntryLog({
    this.id,
    required this.type,
    this.referenceId,
    this.name,
    required this.entryTime,
    this.exitTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'reference_id': referenceId,
      'name': name,
      'entry_time': entryTime,
      'exit_time': exitTime,
    };
  }

  factory EntryLog.fromMap(Map<String, dynamic> map) {
    return EntryLog(
      id: map['id'],
      type: map['type'],
      referenceId: map['reference_id'],
      name: map['name'],
      entryTime: map['entry_time'],
      exitTime: map['exit_time'],
    );
  }
}
