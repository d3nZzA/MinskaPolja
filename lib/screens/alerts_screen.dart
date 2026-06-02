import 'package:flutter/material.dart';

import '../services/alert_service.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final alerts = AlertService.alerts;

    return Scaffold(

      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,

        title: const Text(
          "Historija upozorenja",
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: alerts.isEmpty

          ? const Center(
              child: Text(
                "Nema upozorenja",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
            )

          : ListView.builder(

              itemCount: alerts.length,

              itemBuilder: (context, index) {

                final alert = alerts[index];

                return Card(

                  color: Colors.grey[900],

                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: ListTile(

                    leading: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.red,
                      size: 35,
                    ),

                    title: Text(
                      alert.type,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        const SizedBox(height: 8),

                        Text(
                          alert.message,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "📍 ${alert.latitude.toStringAsFixed(5)}, ${alert.longitude.toStringAsFixed(5)}",
                          style: const TextStyle(
                            color: Colors.white70,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          "🕒 ${alert.time}",
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}