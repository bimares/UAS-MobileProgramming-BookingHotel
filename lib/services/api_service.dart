import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uas_mobile_programming/models/booking_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  // GET semua booking
  Future<List<Booking>> getBookings() async {
    final response = await http.get(Uri.parse('$baseUrl/bookings'));
    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((json) => Booking.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil data booking');
    }
  }

  // POST tambah booking
  Future<Booking> createBooking(Booking booking) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(booking.toJson()),
    );
    if (response.statusCode == 201) {
      return Booking.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal menambah booking');
    }
  }

  // PUT update booking
  Future<Booking> updateBooking(Booking booking) async {
    final response = await http.put(
      Uri.parse('$baseUrl/bookings/${booking.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(booking.toJson()),
    );
    if (response.statusCode == 200) {
      return Booking.fromJson(json.decode(response.body));
    } else {
      throw Exception('Gagal mengupdate booking');
    }
  }

  // DELETE booking
  Future<void> deleteBooking(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/bookings/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus booking');
    }
  }
}