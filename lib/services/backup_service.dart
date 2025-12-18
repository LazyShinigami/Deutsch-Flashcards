import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deutsch_flashcards/services/database_functions.dart';

class BackupService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // backup all sql data to firestore
  static Future<void> backupToFirestore(String email) async {
    final db = await DBService.database;

    // Fetch all records from local SQLite
    final localRecords = await db.query(DBService.tableName);

    final userBackupRef = _firestore
        .collection("backups")
        .doc(email)
        .collection("words");

    // -------------------------------------------------------------
    // 1️⃣ GET ALL FIRESTORE RECORDS FIRST
    //    We use this to detect deletions and remove items from Firestore
    // -------------------------------------------------------------
    final firestoreSnapshot = await userBackupRef.get();
    final firestoreWords = firestoreSnapshot.docs.map((d) => d.id).toSet();

    // -------------------------------------------------------------
    // 2️⃣ CREATE A SET OF ALL LOCAL WORDS
    //    Used to detect SQL → Firestore deletions
    // -------------------------------------------------------------
    final localWords = localRecords
        .map((rec) => rec[DBService.colWord] as String)
        .toSet();

    // -------------------------------------------------------------
    // 3️⃣ DELETE WORDS FROM FIRESTORE THAT NO LONGER EXIST IN SQLITE
    // -------------------------------------------------------------
    for (final word in firestoreWords) {
      if (!localWords.contains(word)) {
        // Word was deleted locally → delete from Firestore too
        await userBackupRef.doc(word).delete();
      }
    }

    // -------------------------------------------------------------
    // 4️⃣ UPSERT (NO DUPLICATES)
    //    Use the word itself as the Firestore document ID.
    //    If it exists → update
    //    If not → create
    // -------------------------------------------------------------
    for (var record in localRecords) {
      final word = record[DBService.colWord];

      await userBackupRef.doc('$word').set({
        "word": word,
        "meaning": record[DBService.colMeaning],
        "usage": record[DBService.colUsage],
        "category": record[DBService.colCategory],
        "pinned": record[DBService.colPinned] == 1,
        "updatedAt": FieldValue.serverTimestamp(),
      });
    }

    print("Backup (with sync + dedupe) completed.");
  }

  static Future<void> restoreFromFirestore(String email) async {
    final userBackupRef = _firestore
        .collection("backups")
        .doc(email)
        .collection("words");

    // -------------------------------------------------------------
    // 1️⃣ GET ALL FIRESTORE RECORDS
    // -------------------------------------------------------------
    final snapshot = await userBackupRef.get();

    // -------------------------------------------------------------
    // 2️⃣ GET ALL EXISTING LOCAL WORDS
    //    (to prevent duplicates)
    // -------------------------------------------------------------
    final db = await DBService.database;
    final localRows = await db.query(DBService.tableName);

    final localWords = localRows
        .map((row) => row[DBService.colWord] as String)
        .toSet(); // Faster lookup

    // -------------------------------------------------------------
    // 3️⃣ RESTORE: ADD ONLY MISSING RECORDS
    // -------------------------------------------------------------
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final word = data["word"] ?? "";

      // Skip if already present locally
      if (localWords.contains(word)) continue;

      // Insert new record to SQL
      await DBService.addRecordToRestoredBackup(
        word: word,
        meaning: data["meaning"] ?? "",
        usage: data["usage"] ?? "",
        category: data["category"] ?? "",
        pinned: data["pinned"] == true,
      );
    }

    print("Restore completed (no duplicates, no deletions).");
  }
}
