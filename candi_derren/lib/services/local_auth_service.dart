import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:shared_preferences/shared_preferences.dart';

class UserCredentials {
  const UserCredentials({
    required this.name,
    required this.username,
    required this.password,
  });

  final String name;
  final String username;
  final String password;
}

enum RegistrationResult { registered, alreadyRegistered, storageFailure }

class LocalAuthService {
  const LocalAuthService();

  static const _nameKey = 'name';
  static const _usernameKey = 'username';
  static const _passwordKey = 'password';
  static const _encryptionKey = 'key';
  static const _initializationVectorKey = 'iv';
  static const _credentialKeys = [
    _nameKey,
    _usernameKey,
    _passwordKey,
    _encryptionKey,
    _initializationVectorKey,
  ];

  Future<RegistrationResult> register({
    required String name,
    required String username,
    required String password,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.containsKey(_usernameKey)) {
      return RegistrationResult.alreadyRegistered;
    }

    final saved = await _saveCredentials(
      preferences,
      UserCredentials(name: name, username: username, password: password),
    );
    return saved
        ? RegistrationResult.registered
        : RegistrationResult.storageFailure;
  }

  Future<UserCredentials?> readCredentials() async {
    final preferences = await SharedPreferences.getInstance();
    final encryptedName = preferences.getString(_nameKey);
    final encryptedUsername = preferences.getString(_usernameKey);
    final encryptedPassword = preferences.getString(_passwordKey);
    final key = preferences.getString(_encryptionKey);
    final iv = preferences.getString(_initializationVectorKey);
    if (_credentialKeys.every((key) => preferences.getString(key) == null)) {
      return null;
    }

    if (encryptedName == null ||
        encryptedUsername == null ||
        encryptedPassword == null ||
        key == null ||
        iv == null) {
      throw const FormatException('Stored authentication data is invalid.');
    }

    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromBase64(key)),
    );
    final initializationVector = encrypt.IV.fromBase64(iv);
    return UserCredentials(
      name: encrypter.decrypt64(encryptedName, iv: initializationVector),
      username: encrypter.decrypt64(
        encryptedUsername,
        iv: initializationVector,
      ),
      password: encrypter.decrypt64(
        encryptedPassword,
        iv: initializationVector,
      ),
    );
  }

  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    final credentials = await readCredentials();
    return credentials != null &&
        credentials.username == username &&
        credentials.password == password;
  }

  Future<bool> updateName(String name) async {
    final preferences = await SharedPreferences.getInstance();
    final credentials = await readCredentials();
    if (credentials == null) {
      return false;
    }

    return _saveCredentials(
      preferences,
      UserCredentials(
        name: name,
        username: credentials.username,
        password: credentials.password,
      ),
    );
  }

  Future<bool> _saveCredentials(
    SharedPreferences preferences,
    UserCredentials credentials,
  ) async {
    final key = encrypt.Key.fromSecureRandom(32);
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final savedValues = [
      await preferences.setString(
        _nameKey,
        encrypter.encrypt(credentials.name, iv: iv).base64,
      ),
      await preferences.setString(
        _usernameKey,
        encrypter.encrypt(credentials.username, iv: iv).base64,
      ),
      await preferences.setString(
        _passwordKey,
        encrypter.encrypt(credentials.password, iv: iv).base64,
      ),
      await preferences.setString(_encryptionKey, key.base64),
      await preferences.setString(_initializationVectorKey, iv.base64),
    ];

    if (savedValues.every((saved) => saved)) {
      return true;
    }

    await Future.wait(_credentialKeys.map(preferences.remove));
    return false;
  }
}
