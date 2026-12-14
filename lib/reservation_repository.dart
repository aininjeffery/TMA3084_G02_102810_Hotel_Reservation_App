import 'package:cloud_firestore/cloud_firestore.dart';

import 'room_type.dart';

class Reservation {
  const Reservation({
    required this.guestName,
    required this.phone,
    required this.checkIn,
    required this.guests,
    required this.room,
    required this.breakfast,
  });

  final String guestName;
  final String phone;
  final DateTime checkIn;
  final int guests;
  final RoomPreference room;
  final bool breakfast;
}

abstract class ReservationRepository {
  Future<void> save(Reservation reservation);
}

/// Used by the Lab 06 tests, so they need no Firebase.
class NoopReservationRepository implements ReservationRepository {
  const NoopReservationRepository();

  @override
  Future<void> save(Reservation reservation) async {}
}

class FirestoreReservationRepository implements ReservationRepository {
  FirestoreReservationRepository(this._db, this._userId);

  final FirebaseFirestore _db;
  final String? Function() _userId;

  @override
  Future<void> save(Reservation reservation) async {
    await _db.collection('reservations').add({
      'userId': _userId(),
      'guestName': reservation.guestName,
      'phone': reservation.phone,
      'checkIn': Timestamp.fromDate(reservation.checkIn),
      'guests': reservation.guests,
      'roomType': reservation.room.name,
      'breakfast': reservation.breakfast,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
