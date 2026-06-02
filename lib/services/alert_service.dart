import '../models/alert_model.dart';

class AlertService {

  static List<AlertModel> alerts = [];

  static void addAlert(AlertModel alert) {

    alerts.insert(0, alert);
  }
}