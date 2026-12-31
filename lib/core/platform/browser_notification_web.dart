import 'dart:js_interop';
import 'package:web/web.dart' as web;

bool get browserNotificationsSupported => true;

Future<bool> requestBrowserNotificationPermission() async {
  try {
    if (web.Notification.permission == 'granted') return true;
    final result = await web.Notification.requestPermission().toDart;
    return result.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

void showBrowserNotification(String title, String body) {
  try {
    if (web.Notification.permission == 'granted') {
      web.Notification(title, web.NotificationOptions(body: body));
    }
  } catch (_) {}
}
