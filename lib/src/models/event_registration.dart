import 'package:cloud_firestore/cloud_firestore.dart';

class EventRegistration {
  const EventRegistration({
    required this.eventId,
    required this.reminderEnabled,
    required this.reminderOffsetMinutes,
  });

  final String eventId;
  final bool reminderEnabled;
  final int reminderOffsetMinutes;

  factory EventRegistration.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    return EventRegistration(
      eventId: snapshot.id,
      reminderEnabled: data['reminderEnabled'] as bool? ?? false,
      reminderOffsetMinutes:
          (data['reminderOffsetMinutes'] as num?)?.toInt() ?? 60,
    );
  }
}
