import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/firebase_constants.dart';

/// One-time seed service that populates the Firestore `questionnaires` collection
/// from the bundled `assets/data.json` file.
///
/// Only writes to Firestore when the collection is empty, making it safe to call
/// on every app launch without creating duplicates.
class SeederService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Seeds Firestore with questionnaires from `data.json` if collection is empty.
  ///
  /// Uses a batch write so all documents are committed atomically.
  Future<void> seedQuestionnairesIfNeeded() async {
    try {
      // Check if any documents already exist in the collection.
      final snapshot = await _firestore
          .collection(FirebaseConstants.questionnairesCollection)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Collection already seeded — nothing to do.
        return;
      }

      // Load and decode the local seed file using the AppAssets constant.
      final String jsonString = await rootBundle.loadString(AppAssets.dataJson);
      final List<dynamic> rawList = json.decode(jsonString) as List<dynamic>;

      // Use a batch to write all documents in a single network round-trip.
      final WriteBatch batch = _firestore.batch();
      for (final raw in rawList) {
        final Map<String, dynamic> data = raw as Map<String, dynamic>;
        final String id = data['id'] as String;
        final docRef = _firestore
            .collection(FirebaseConstants.questionnairesCollection)
            .doc(id);
        batch.set(docRef, data);
      }

      await batch.commit();
    } catch (e) {
      // Non-fatal: seeding failure should not crash the app.
      debugPrint('[SeederService] Failed to seed questionnaires: $e');
    }
  }
}
