// TODO Implement this library.
import 'package:geolocator/geolocator.dart';

class LocationService {
  // --- JKUAT Testing Coordinates (Example: Main Gate) ---
  // Replace these with the coordinates of your specific classroom!
  final double targetLat = -1.09845; 
  final double targetLong = 37.012912;
  final double radiusInMeters = 30.0;

  Future<bool> isStudentInClass() async {
    // 1. Check if GPS hardware is turned on
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    // 2. Check if the user has given the app permission to use GPS
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    // 3. Get the phone's current live position
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // 4. Calculate the distance between the student and the classroom
    double distance = Geolocator.distanceBetween(
      position.latitude, 
      position.longitude, 
      targetLat, 
      targetLong
    );

    // 5. Return 'true' if they are within 50 meters, otherwise 'false'
    return distance <= radiusInMeters;
  }
}