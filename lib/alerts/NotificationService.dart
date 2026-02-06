import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:lmsv2/api/ApiConfig.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Noti.dart';

class NotificationService {
  static Timer? _timer;

  static void startPolling() async {
    print('Started Service');
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    Noti.initialize(flutterLocalNotificationsPlugin);
    // Ensure any previous timer is canceled
    _timer?.cancel();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _timer = Timer.periodic(Duration(minutes: 1), (_) async {
      try {
        String? userId = prefs.getString('user_id');

        if (userId == null) {
          print("User ID not found in SharedPreferences");
          return;
        }

        print("Checking notifications for user_id: $userId");

        final response = await http.get(
          Uri.parse(
              '${ApiConfig.apiBaseUrl}notifications/user?user_id=$userId'),
          headers: {"Accept": "application/json"},
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          if (data['status'] == true) {
            final List<dynamic> notifications = data['data'];

            for (var notif in notifications) {
              bool isBroadcast = notif['isBroadcast'] == true;
              String? notifUserId = notif['user_id']?.toString();

              String title = notif['title'] ?? 'No Title';
                String body = notif['description'] ?? 'No Description';

                await Noti.showBigTextNotification(
                  id: Random().nextInt(100),
                  title: title,
                  body: body,
                  fln: flutterLocalNotificationsPlugin,
                  imageUrl: notif['media_type'] == 'image'
                      ? notif['media_link']
                      : null,
                );

                print("Notification shown: $title");
            }
          } else {
            print("Server returned status false: ${data['message']}");
          }
        } else {
          print("Failed to fetch notifications: ${response.statusCode}");
        }
      } catch (e) {
        print("Error in notification polling: $e");
      }
    });
  }

  static void stopPolling() {
    _timer?.cancel();
  }
}
