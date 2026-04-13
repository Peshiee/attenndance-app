import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  // 1. GET DEVICE IDENTIFIER (Anti-Proxy Mechanism)
  Future<String> getDeviceIdentifier() async {
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await _deviceInfo.androidInfo;
        return androidInfo.id; // Unique hardware ID for Android
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await _deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? "unknown_ios";
      }
      return "unsupported_platform";
    } catch (e) {
      return "device_id_error: $e";
    }
  }

  // 2. VERIFY STUDENT & DEVICE (Authentication + Security)
  Future<String> verifyStudentAndDevice(String studentId, String currentDeviceId) async {
    try {
      DocumentSnapshot userDoc = await _db.collection('users').doc(studentId).get();

      if (!userDoc.exists) {
        return "Student ID not found.";
      }

      Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
      String? registeredDeviceId = data['device_id'];

      // If no device is registered yet, link this one
      if (registeredDeviceId == null || registeredDeviceId.isEmpty) {
        await _db.collection('users').doc(studentId).update({'device_id': currentDeviceId});
        return "success";
      }

      // Proxy Check
      if (registeredDeviceId != currentDeviceId) {
        return "Proxy Error: This ID is already linked to another device.";
      }

      return "success";
    } catch (e) {
      return "Database Error: $e";
    }
  }

  // 3. RECORD ATTENDANCE (Record Keeping)
  Future<void> recordAttendance({
    required String studentId,
    required String classCode,
    required double lat,
    required double long,
  }) async {
    try {
      await _db.collection('attendance_logs').add({
        'student_id': studentId,
        'class_code': classCode,
        'timestamp': FieldValue.serverTimestamp(),
        'location': GeoPoint(lat, long),
        'status': 'Present',
      });
    } catch (e) {
      // Corrected the braces here
      print("Database Error: $e");
      throw Exception("Failed to save record");
    }
  }
}