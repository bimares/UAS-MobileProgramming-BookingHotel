const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const PORT = 3000;

app.use(cors());
app.use(bodyParser.json());

// ========== DATA BOOKING HOTEL ==========
let bookings = [
  { 
    id: 1, 
    namaTamu: 'Budi Santoso',
    nomorKamar: '101',
    tipeKamar: 'Deluxe',
    tanggalCheckIn: '2026-07-01',
    tanggalCheckOut: '2026-07-03',
    waktuCheckIn: '14:00',
    status: 'Confirmed'
  },
  { 
    id: 2, 
    namaTamu: 'Siti Rahayu',
    nomorKamar: '205',
    tipeKamar: 'Suite',
    tanggalCheckIn: '2026-07-05',
    tanggalCheckOut: '2026-07-07',
    waktuCheckIn: '15:30',
    status: 'Pending'
  },
];

// ========== API ENDPOINTS ==========

// GET semua booking
app.get('/api/bookings', (req, res) => {
  res.json(bookings);
});

// GET booking by ID
app.get('/api/bookings/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const booking = bookings.find(b => b.id === id);
  if (booking) {
    res.json(booking);
  } else {
    res.status(404).json({ message: 'Booking tidak ditemukan' });
  }
});

// POST tambah booking baru
app.post('/api/bookings', (req, res) => {
  const newBooking = {
    id: bookings.length + 1,
    namaTamu: req.body.namaTamu,
    nomorKamar: req.body.nomorKamar,
    tipeKamar: req.body.tipeKamar,
    tanggalCheckIn: req.body.tanggalCheckIn,
    tanggalCheckOut: req.body.tanggalCheckOut,
    waktuCheckIn: req.body.waktuCheckIn,
    status: req.body.status || 'Pending',
  };
  bookings.push(newBooking);
  res.status(201).json(newBooking);
});

// PUT update booking
app.put('/api/bookings/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const index = bookings.findIndex(b => b.id === id);
  if (index !== -1) {
    bookings[index] = { ...bookings[index], ...req.body };
    res.json(bookings[index]);
  } else {
    res.status(404).json({ message: 'Booking tidak ditemukan' });
  }
});

// DELETE booking
app.delete('/api/bookings/:id', (req, res) => {
  const id = parseInt(req.params.id);
  const index = bookings.findIndex(b => b.id === id);
  if (index !== -1) {
    bookings.splice(index, 1);
    res.json({ message: 'Booking berhasil dihapus' });
  } else {
    res.status(404).json({ message: 'Booking tidak ditemukan' });
  }
});

app.listen(PORT, () => {
  console.log(`🚀 Server Hotel berjalan di http://localhost:${PORT}`);
});