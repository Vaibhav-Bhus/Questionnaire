/// Constants for Hive local storage to avoid magic strings across the codebase.
class HiveConstants {
  /// The name of the Hive box that stores all local submission snapshots.
  static const String submissionsBox = 'submissionsBox';

  /// Key for the list of raw submission maps stored inside the box.
  static const String submissionsKey = 'submissions';

  /// The name of the Hive box that caches Firestore questionnaire data.
  static const String questionnairesBox = 'questionnairesBox';

  /// Key for the list of cached questionnaire maps.
  static const String questionnairesKey = 'questionnaires';
}
