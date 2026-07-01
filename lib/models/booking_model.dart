class Booking {
  final int? id;
  final String namaTamu;
  final String nomorKamar;
  final String tipeKamar;
  final String tanggalCheckIn;
  final String tanggalCheckOut;
  final String waktuCheckIn;
  final String status;

  Booking({
    this.id,
    required this.namaTamu,
    required this.nomorKamar,
    required this.tipeKamar,
    required this.tanggalCheckIn,
    required this.tanggalCheckOut,
    required this.waktuCheckIn,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'namaTamu': namaTamu,
      'nomorKamar': nomorKamar,
      'tipeKamar': tipeKamar,
      'tanggalCheckIn': tanggalCheckIn,
      'tanggalCheckOut': tanggalCheckOut,
      'waktuCheckIn': waktuCheckIn,
      'status': status,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      namaTamu: json['namaTamu'] ?? '',
      nomorKamar: json['nomorKamar'] ?? '',
      tipeKamar: json['tipeKamar'] ?? '',
      tanggalCheckIn: json['tanggalCheckIn'] ?? '',
      tanggalCheckOut: json['tanggalCheckOut'] ?? '',
      waktuCheckIn: json['waktuCheckIn'] ?? '',
      status: json['status'] ?? 'Pending',
    );
  }
}