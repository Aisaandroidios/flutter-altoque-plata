class Validators {

  // static bool isValidPhoneNumber(String phoneNumber) {
  //   final RegExp regex = RegExp(r'^9\d{8}$');
  //   return regex.hasMatch(phoneNumber);
  // }


  static bool isValidPhoneNumber(String phoneNumber) {
    final RegExp regex = RegExp(r'^\d{9}$');
    return regex.hasMatch(phoneNumber);
  }
}
