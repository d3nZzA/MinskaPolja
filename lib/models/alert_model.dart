class AlertModel {

  final String message;
  final DateTime time;
  final String type;


  final double latitude;
  final double longitude;

  AlertModel({
    required this.message,
    required this.time,
    required this.type,
    required this.latitude,
    required this.longitude,
  });
}