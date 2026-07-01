import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uas_mobile_programming/services/api_service.dart';
import 'package:uas_mobile_programming/models/booking_model.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final ApiService _api = ApiService();
  List<Booking> _bookings = [];
  bool _isLoading = true;

  // Controllers untuk form
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nomorKamarController = TextEditingController();
  
  // Untuk DatePicker & TimePicker
  DateTime _selectedCheckIn = DateTime.now();
  DateTime _selectedCheckOut = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedWaktu = TimeOfDay.now();
  
  // Untuk Dropdown
  String _selectedTipeKamar = 'Deluxe';
  String _selectedStatus = 'Pending';
  
  int? _editId;

  // ========== FITUR AUTOCOMPLETE ==========
  // Daftar nama tamu untuk autocomplete
  final List<String> _daftarNamaTamu = [
    'Budi Santoso',
    'Siti Rahayu',
    'Ahmad Fauzi',
    'Dewi Lestari',
    'Rudi Hartono',
    'Maya Sari',
    'Andi Wijaya',
    'Rina Amelia',
    'Joko Widodo',
    'Susanti Dewi',
    'Agus Salim',
    'Fatimah Zahra',
  ];

  // List opsi untuk dropdown
  final List<String> _tipeKamarOptions = [
    'Standard',
    'Deluxe',
    'Suite',
    'Presidential',
  ];
  
  final List<String> _statusOptions = [
    'Pending',
    'Confirmed',
    'Checked In',
    'Checked Out',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Format tanggal
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Format waktu
  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // Load data dari API
  Future<void> _loadData() async {
    try {
      final data = await _api.getBookings();
      setState(() {
        _bookings = data;
        _isLoading = false;
      });
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ========== FITUR VALIDASI CHECK-OUT ==========
  // Pilih Tanggal Check-in
  Future<void> _selectCheckIn(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedCheckIn,
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(() {
        _selectedCheckIn = picked;
        // Auto set check-out minimal 1 hari setelah check-in
        if (_selectedCheckOut.isBefore(_selectedCheckIn.add(const Duration(days: 1)))) {
          _selectedCheckOut = _selectedCheckIn.add(const Duration(days: 1));
        }
      });
      // Toast notifikasi sukses pilih tanggal
      Fluttertoast.showToast(
        msg: 'Check-in: ${_formatDate(picked)}',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    }
  }

  // Pilih Tanggal Check-out dengan VALIDASI
  Future<void> _selectCheckOut(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedCheckOut,
      firstDate: _selectedCheckIn.add(const Duration(days: 1)), // Minimal H+1
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      // ========== VALIDASI: Check-out tidak boleh sebelum Check-in ==========
      if (picked.isBefore(_selectedCheckIn) || picked.isAtSameMomentAs(_selectedCheckIn)) {
        Fluttertoast.showToast(
          msg: '⚠️ Check-out harus minimal 1 hari setelah Check-in!',
          backgroundColor: Colors.red,
          textColor: Colors.white,
          gravity: ToastGravity.CENTER,
        );
        return;
      }
      
      setState(() {
        _selectedCheckOut = picked;
      });
      
      // Toast notifikasi sukses pilih tanggal
      Fluttertoast.showToast(
        msg: 'Check-out: ${_formatDate(picked)}',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    }
  }

  // Pilih Waktu Check-in
  Future<void> _selectWaktu(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedWaktu,
    );
    if (picked != null) {
      setState(() {
        _selectedWaktu = picked;
      });
      // Toast notifikasi sukses pilih waktu
      Fluttertoast.showToast(
        msg: 'Waktu Check-in: ${_formatTime(picked)}',
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    }
  }

  // ========== TAMBAH BOOKING DENGAN TOAST ==========
  Future<void> _addBooking() async {
    final nama = _namaController.text.trim();
    final nomorKamar = _nomorKamarController.text.trim();

    // Validasi form
    if (nama.isEmpty || nomorKamar.isEmpty) {
      Fluttertoast.showToast(
        msg: '⚠️ Nama dan Nomor Kamar harus diisi!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      return;
    }

    // ========== VALIDASI TAMBAHAN: Check-out harus setelah Check-in ==========
    if (_selectedCheckOut.isBefore(_selectedCheckIn) || 
        _selectedCheckOut.isAtSameMomentAs(_selectedCheckIn)) {
      Fluttertoast.showToast(
        msg: '⚠️ Check-out harus minimal 1 hari setelah Check-in!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      return;
    }

    final booking = Booking(
      namaTamu: nama,
      nomorKamar: nomorKamar,
      tipeKamar: _selectedTipeKamar,
      tanggalCheckIn: _formatDate(_selectedCheckIn),
      tanggalCheckOut: _formatDate(_selectedCheckOut),
      waktuCheckIn: _formatTime(_selectedWaktu),
      status: _selectedStatus,
    );

    try {
      await _api.createBooking(booking);
      // ========== TOAST NOTIFIKASI SUKSES ==========
      Fluttertoast.showToast(
        msg: '✅ Booking berhasil ditambahkan untuk $nama!',
        backgroundColor: Colors.green,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      _clearForm();
      _loadData();
    } catch (e) {
      Fluttertoast.showToast(
        msg: '❌ Error: $e',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  // ========== UPDATE BOOKING DENGAN TOAST ==========
  Future<void> _updateBooking() async {
    if (_editId == null) return;

    final nama = _namaController.text.trim();
    final nomorKamar = _nomorKamarController.text.trim();

    if (nama.isEmpty || nomorKamar.isEmpty) {
      Fluttertoast.showToast(
        msg: '⚠️ Nama dan Nomor Kamar harus diisi!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      return;
    }

    // ========== VALIDASI Check-out ==========
    if (_selectedCheckOut.isBefore(_selectedCheckIn) || 
        _selectedCheckOut.isAtSameMomentAs(_selectedCheckIn)) {
      Fluttertoast.showToast(
        msg: '⚠️ Check-out harus minimal 1 hari setelah Check-in!',
        backgroundColor: Colors.red,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      return;
    }

    final booking = Booking(
      id: _editId,
      namaTamu: nama,
      nomorKamar: nomorKamar,
      tipeKamar: _selectedTipeKamar,
      tanggalCheckIn: _formatDate(_selectedCheckIn),
      tanggalCheckOut: _formatDate(_selectedCheckOut),
      waktuCheckIn: _formatTime(_selectedWaktu),
      status: _selectedStatus,
    );

    try {
      await _api.updateBooking(booking);
      // ========== TOAST NOTIFIKASI SUKSES ==========
      Fluttertoast.showToast(
        msg: '✅ Booking berhasil diupdate untuk $nama!',
        backgroundColor: Colors.green,
        textColor: Colors.white,
        gravity: ToastGravity.CENTER,
      );
      _clearForm();
      _loadData();
    } catch (e) {
      Fluttertoast.showToast(
        msg: '❌ Error: $e',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  // ========== HAPUS BOOKING DENGAN KONFIRMASI ==========
  Future<void> _deleteBooking(int id) async {
    // ========== KONFIRMASI SEBELUM HAPUS ==========
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah Anda yakin ingin menghapus booking ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _api.deleteBooking(id);
                // ========== TOAST NOTIFIKASI SUKSES ==========
                Fluttertoast.showToast(
                  msg: '✅ Booking berhasil dihapus!',
                  backgroundColor: Colors.green,
                  textColor: Colors.white,
                  gravity: ToastGravity.CENTER,
                );
                _loadData();
              } catch (e) {
                Fluttertoast.showToast(
                  msg: '❌ Error: $e',
                  backgroundColor: Colors.red,
                  textColor: Colors.white,
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Bersihkan form
  void _clearForm() {
    _namaController.clear();
    _nomorKamarController.clear();
    _selectedCheckIn = DateTime.now();
    _selectedCheckOut = DateTime.now().add(const Duration(days: 1));
    _selectedWaktu = TimeOfDay.now();
    _selectedTipeKamar = 'Deluxe';
    _selectedStatus = 'Pending';
    _editId = null;
    setState(() {});
  }

  // Isi form untuk edit
  void _fillForm(Booking booking) {
    _namaController.text = booking.namaTamu;
    _nomorKamarController.text = booking.nomorKamar;
    _selectedTipeKamar = booking.tipeKamar;
    _selectedStatus = booking.status;
    _selectedCheckIn = DateTime.parse(booking.tanggalCheckIn);
    _selectedCheckOut = DateTime.parse(booking.tanggalCheckOut);
    _selectedWaktu = TimeOfDay(
      hour: int.parse(booking.waktuCheckIn.split(':')[0]),
      minute: int.parse(booking.waktuCheckIn.split(':')[1]),
    );
    _editId = booking.id;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Hotel'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ========== FORM BOOKING ==========
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        _editId == null ? '🏨 Tambah Booking Baru' : '✏️ Edit Booking',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      
                      // ========== AUTOCOMPLETE untuk Nama Tamu ==========
                      const Text(
                        'Nama Tamu (ketik untuk mencari)',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text == '') {
                            return const Iterable<String>.empty();
                          }
                          return _daftarNamaTamu.where((String option) {
                            return option.toLowerCase().contains(
                              textEditingValue.text.toLowerCase(),
                            );
                          });
                        },
                        onSelected: (String selection) {
                          setState(() {
                            _namaController.text = selection;
                          });
                        },
                        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                          return TextField(
                            controller: controller,
                            focusNode: focusNode,
                            decoration: const InputDecoration(
                              hintText: 'Cari nama tamu...',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.search),
                              suffixIcon: Icon(Icons.arrow_drop_down),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      
                      // Nomor Kamar
                      TextField(
                        controller: _nomorKamarController,
                        decoration: const InputDecoration(
                          labelText: 'Nomor Kamar',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.meeting_room),
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Tipe Kamar (Dropdown)
                      DropdownButtonFormField<String>(
                        value: _selectedTipeKamar,
                        decoration: const InputDecoration(
                          labelText: 'Tipe Kamar',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.hotel),
                        ),
                        items: _tipeKamarOptions.map((String option) {
                          return DropdownMenuItem<String>(
                            value: option,
                            child: Text(option),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedTipeKamar = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      
                      // Tanggal Check-in (DatePicker)
                      InkWell(
                        onTap: () => _selectCheckIn(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today, color: Colors.blue),
                                  const SizedBox(width: 8),
                                  Text(
                                    '📅 Check-in: ${_formatDate(_selectedCheckIn)}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                              const Icon(Icons.arrow_drop_down, color: Colors.blue),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Tanggal Check-out (DatePicker) dengan VALIDASI
                      InkWell(
                        onTap: () => _selectCheckOut(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orange.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today, color: Colors.orange),
                                  const SizedBox(width: 8),
                                  Text(
                                    '📅 Check-out: ${_formatDate(_selectedCheckOut)}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                              const Icon(Icons.arrow_drop_down, color: Colors.orange),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Waktu Check-in (TimePicker)
                      InkWell(
                        onTap: () => _selectWaktu(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.green.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.access_time, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Text(
                                    '⏰ Waktu Check-in: ${_formatTime(_selectedWaktu)}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                              const Icon(Icons.arrow_drop_down, color: Colors.green),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Status (Dropdown)
                      DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status Booking',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.info),
                        ),
                        items: _statusOptions.map((String option) {
                          return DropdownMenuItem<String>(
                            value: option,
                            child: Text(option),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _editId == null ? _addBooking : _updateBooking,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(_editId == null ? '➕ Tambah Booking' : '💾 Update Booking'),
                            ),
                          ),
                          if (_editId != null) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _clearForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('❌ Batal'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // ========== LIST BOOKING ==========
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.list, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    '📋 Daftar Booking (${_bookings.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh, size: 20),
                    onPressed: _loadData,
                    tooltip: 'Refresh',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _bookings.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Icon(Icons.hotel, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Belum ada booking',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            Text(
                              'Tambahkan booking baru di atas',
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _bookings.length,
                        itemBuilder: (context, index) {
                          final booking = _bookings[index];
                          // Warna status
                          Color statusColor = Colors.grey;
                          switch (booking.status) {
                            case 'Confirmed':
                              statusColor = Colors.green;
                              break;
                            case 'Pending':
                              statusColor = Colors.orange;
                              break;
                            case 'Checked In':
                              statusColor = Colors.blue;
                              break;
                            case 'Checked Out':
                              statusColor = Colors.purple;
                              break;
                            case 'Cancelled':
                              statusColor = Colors.red;
                              break;
                          }
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue,
                                child: Text('${booking.id}'),
                              ),
                              title: Text(
                                booking.namaTamu,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('🏠 Kamar ${booking.nomorKamar} - ${booking.tipeKamar}'),
                                  Text(
                                    '📅 ${booking.tanggalCheckIn} → ${booking.tanggalCheckOut}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.access_time, size: 14),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Check-in: ${booking.waktuCheckIn}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          booking.status,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: statusColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _fillForm(booking),
                                    tooltip: 'Edit',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteBooking(booking.id!),
                                    tooltip: 'Hapus',
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                            ),
                          );
                        },
                      ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}