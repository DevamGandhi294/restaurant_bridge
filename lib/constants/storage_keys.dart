/// GetStorage key constants used across the app.
abstract class StorageKeys {
  /// Firestore document ID of the signed-in restaurant (drives auto-login).
  static const String restaurantId   = 'restaurant_id';

  /// Cached email/phone for "Remember me" on login screen.
  static const String savedEmail     = 'saved_email';

  /// Cached display name (avoids extra Firestore read on home screen).
  static const String restaurantName = 'restaurant_name';
  static const String ownerName      = 'owner_name';
  static const String logoUrl        = 'logo_url';
}