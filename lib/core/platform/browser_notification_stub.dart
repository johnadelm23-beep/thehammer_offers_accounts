/// Browser notifications are only available on web.
Future<bool> requestBrowserNotificationPermission() async => false;
void showBrowserNotification(String title, String body) {}
bool get browserNotificationsSupported => false;
