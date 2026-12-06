/// The first admin account, created on first launch if no admin exists.
///
/// CHANGE THESE before shipping: anyone who reads the source can log in
/// as admin on a fresh install until the password is changed.
class AppConfig {
  static const defaultAdminUsername = 'admin';
  static const defaultAdminEmail = 'admin@market.local';
  static const defaultAdminPassword = 'admin123';
}
