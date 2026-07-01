import 'package:flutter/material.dart';

class AuthService {
  // Buat static agar data shared di semua instance
  static final Map<String, String> _users = {};

  // Singleton pattern: satu instance yang dipakai bersama
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Method untuk Register
  Future<String?> register(String email, String password) async {
    email = email.trim();
    password = password.trim();

    if (_users.containsKey(email)) {
      throw Exception('Email sudah terdaftar!');
    }

    if (password.length < 6) {
      throw Exception('Password minimal 6 karakter!');
    }

    _users[email] = password;

    print('=== REGISTER ===');
    print('Users saat ini: $_users');
    print('Email: $email, Password: $password');

    return email;
  }

  // Method untuk Login
  Future<String?> login(String email, String password) async {
    email = email.trim();
    password = password.trim();

    print('=== LOGIN ===');
    print('Email input: "$email"');
    print('Password input: "$password"');
    print('Users saat ini: $_users');

    if (!_users.containsKey(email)) {
      print('Email tidak ditemukan!');
      throw Exception('Email tidak terdaftar!');
    }

    if (_users[email] != password) {
      print('Password salah!');
      throw Exception('Password salah!');
    }

    print('Login berhasil!');
    return email;
  }

  Future<void> logout() async {
    // Simulasi logout
  }

  String? getCurrentUser() {
    return null;
  }
}