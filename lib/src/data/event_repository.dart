import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/campus_event.dart';
import '../models/event_registration.dart';
import 'sample_events.dart';

class EventRepository {
  EventRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _eventsCollection =>
      _firestore.collection('events');

  CollectionReference<Map<String, dynamic>> _registrationsCollection(
    String uid,
  ) {
    return _firestore.collection('users').doc(uid).collection('registrations');
  }

  Stream<List<CampusEvent>> watchEvents() {
    return _eventsCollection.orderBy('dateTime').snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    CampusEvent.fromFirestore(doc),
              )
              .toList(),
        );
  }

  Stream<Map<String, EventRegistration>> watchRegistrations(String uid) {
    return _registrationsCollection(uid).snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              <String, EventRegistration>{
            for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
                in snapshot.docs)
              doc.id: EventRegistration.fromFirestore(doc),
          },
        );
  }

  Future<void> toggleRegistration({
    required String uid,
    required CampusEvent event,
    required bool isRegistered,
  }) async {
    final DocumentReference<Map<String, dynamic>> eventRef =
        _eventsCollection.doc(event.id);
    final DocumentReference<Map<String, dynamic>> registrationRef =
        _registrationsCollection(uid).doc(event.id);

    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> eventSnapshot =
          await transaction.get(eventRef);
      final DocumentSnapshot<Map<String, dynamic>> registrationSnapshot =
          await transaction.get(registrationRef);

      final Map<String, dynamic> eventData =
          eventSnapshot.data() ?? event.toFirestore();
      final int registeredCount =
          (eventData['registeredCount'] as num?)?.toInt() ??
              event.registeredCount;
      final int capacity =
          (eventData['capacity'] as num?)?.toInt() ?? event.capacity;

      if (isRegistered) {
        if (registrationSnapshot.exists) {
          transaction.delete(registrationRef);
        }
        transaction.set(
          eventRef,
          <String, dynamic>{
            ...eventData,
            'registeredCount': registeredCount > 0 ? registeredCount - 1 : 0,
          },
          SetOptions(merge: true),
        );
        return;
      }

      if (registrationSnapshot.exists) {
        return;
      }

      if (registeredCount >= capacity) {
        throw StateError('This event is already full.');
      }

      transaction.set(
        registrationRef,
        <String, dynamic>{
          'eventId': event.id,
          'reminderEnabled': false,
          'reminderOffsetMinutes': 60,
          'registeredAt': FieldValue.serverTimestamp(),
        },
      );
      transaction.set(
        eventRef,
        <String, dynamic>{
          ...eventData,
          'registeredCount': registeredCount + 1,
        },
        SetOptions(merge: true),
      );
    });
  }

  Future<void> setReminder({
    required String uid,
    required String eventId,
    required bool enabled,
    required int reminderOffsetMinutes,
  }) async {
    final DocumentReference<Map<String, dynamic>> registrationRef =
        _registrationsCollection(uid).doc(eventId);

    await registrationRef.set(
      <String, dynamic>{
        'eventId': eventId,
        'reminderEnabled': enabled,
        'reminderOffsetMinutes': reminderOffsetMinutes,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> seedSampleEvents() async {
    final WriteBatch batch = _firestore.batch();
    for (final CampusEvent event in sampleEvents) {
      batch.set(
        _eventsCollection.doc(event.id),
        event.toFirestore(),
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }
}
