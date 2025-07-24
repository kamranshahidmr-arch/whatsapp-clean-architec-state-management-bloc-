import 'package:flutter/widgets.dart';

class TextFormFieldProvider extends ChangeNotifier {
  String _email = "";
  String _password = "";
  String _userName = "";
  String _phoneNumber = "";
  String _confirmPassword = "";
  bool _isObscurePassword = true;
  bool _isObscureConfirmPassword = true;

  String get confirmPassword => _confirmPassword;

  String get userName => _userName;

  bool get isObscurePassword => _isObscurePassword;

  String get phoneNumber => _phoneNumber;

  bool get isObscureConfirmPassword => _isObscureConfirmPassword;

  String? get email => _email;

  String? get password => _password;

  void setEmail(String email) {
    _email = email;
    notifyListeners();
  }

  void setPassword(String password) {
    _password = password;
    notifyListeners();
  }

  void setUserName(String userName) {
    _userName = userName;
    notifyListeners();
  }

  void setPhoneNumber(String phoneNumber) {
    _phoneNumber = phoneNumber;
    notifyListeners();
  }

  void setConfirmPassword(String confirmPassword) {
    _confirmPassword = confirmPassword;
    notifyListeners();
  }

  Future<bool> checkPasswordsMatch() async {
    if (_password != _confirmPassword) {
      return true;
    }
    return false;
  }

  Future<bool> checkLength() async {
    final lengthBool = _password.length < 6 && _confirmPassword.length < 6;
    if (lengthBool) {
      return true;
    } else {
      return false;
    }
  }

  void clearFields() {
    _email = "";
    _password = "";
    _confirmPassword = "";
    _userName = "";
    _isObscureConfirmPassword = true;
    _isObscurePassword = true;
    notifyListeners();
  }

  void togglePasswordObscure() {
    _isObscurePassword = !_isObscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordObscure() {
    _isObscureConfirmPassword = !_isObscureConfirmPassword;
    notifyListeners();
  }
}
