import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/announcements.dart';

class AnnouncementService {
  static const String databaseUrl =
      'https://smart-campus-app-fc5fc-default-rtdb.firebaseio.com/';

  final DatabaseReference announcementsRef =
      FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: databaseUrl,
  ).ref('announcements');

  // Listen for real-time announcement updates.
  Stream<List<Announcement>> getAnnouncements() {
    return announcementsRef.onValue.map((event) {
      final value = event.snapshot.value;

      if (value == null) {
        return <Announcement>[];
      }

      if (value is! Map) {
        return <Announcement>[];
      }

      final announcements = <Announcement>[];

      value.forEach((key, item) {
        if (item is Map) {
          announcements.add(
            Announcement.fromMap(key.toString(), item),
          );
        }
      });

      announcements.sort(
        (a, b) => b.timestamp.compareTo(a.timestamp),
      );

      return announcements;
    });
  }

  // Add a new announcement.
  Future<void> addAnnouncement({
    required String title,
    required String body,
  }) async {
    final newAnnouncement = announcementsRef.push();

    await newAnnouncement.set({
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': ServerValue.timestamp,
    });
  }

  // Edit an existing announcement.
  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    await announcementsRef.child(id).update({
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': ServerValue.timestamp,
    });
  }

  // Delete an announcement.
  Future<void> deleteAnnouncement(String id) async {
    await announcementsRef.child(id).remove();
  }
}