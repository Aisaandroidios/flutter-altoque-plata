import 'package:shared_preferences/shared_preferences.dart';

class UserDataHelper {

  static const String _keyPhoneNumber = 'phone_number';
  static const String _keyToken = 'token';
  static const String _keyUserId = 'user_id';
  static const String _keyCacheData = 'cacheData';
  static const String _keyReviewDialogShown = 'review_dialog_shown';

  static Future<void> saveUserData(String phoneNumber, String token, int? userId ,int cacheData) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      await prefs.setString(_keyPhoneNumber, phoneNumber);
      await prefs.setString(_keyToken, token);
      if (userId != null) {
        await prefs.setInt(_keyUserId, userId);
      } else {
        await prefs.remove(_keyUserId);
      }
      await prefs.setInt(_keyCacheData, cacheData);
    } catch (e) {
      print('Failed to save user data: $e');
    }
  }

  static Future<String?> getToken() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyToken);
    } catch (e) {
      // print('Failed to get token: $e');
      return null;
    }
  }

  static Future<int?> getUserId() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_keyUserId);
    } catch (e) {
      return null;
    }
  }

  static Future<int?> getCacheData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_keyCacheData);
    } catch (e) {

      return null;
    }
  }

  static Future<String?> getPhoneNumber() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString(_keyPhoneNumber);
    } catch (e) {

      return null;
    }
  }

  static Future<void> clearUserData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyPhoneNumber);
      await prefs.remove(_keyToken);
      await prefs.remove(_keyUserId);
      await prefs.remove(_keyCacheData);

    } catch (e) {
      print('Failed to clear user data: $e');
    }
  }


  static Future<void> clearUserToken() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);
      await prefs.remove(_keyUserId);

    } catch (e) {
      print('Failed to clear user data: $e');
    }
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<bool> hasShownReviewDialog() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyReviewDialogShown) ?? false;
    } catch (e) {

      return false;
    }
  }


  static Future<void> setReviewDialogShown() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyReviewDialogShown, true);
    } catch (e) {
      print('Failed to save review dialog status: $e');
    }
  }
}
