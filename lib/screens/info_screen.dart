import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("O aplikaciji"),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [

            Text(
              "MineSafe Navigator",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            SizedBox(height: 16),

            Text(
              "Ova aplikacija je razvijena kao studentski projekat na Fakultetu za saobraćaj i komunikacije UNSA.",
              style: TextStyle(fontSize: 16),
            ),

            SizedBox(height: 12),

            Text(
              "Projekat je realizovan u okviru predmeta:",
              style: TextStyle(fontSize: 16),
            ),

            SizedBox(height: 8),

            Text(
              "- Lokacijski i navigacijski sistemi\n"
              "- Geoinformacioni sistemi",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),

            SizedBox(height: 16),

            Text(
              "Opis aplikacije:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            Text(
              "Aplikacija koristi GIS podatke (QGIS) za prikaz minskih polja u Federaciji Bosne i Hercegovine. "
              "Korisniku se u realnom vremenu prikazuje njegova lokacija i šalju upozorenja ukoliko se nalazi "
              "u blizini ili unutar minskog područja.",
              style: TextStyle(fontSize: 16),
            ),

            SizedBox(height: 16),

            Text(
              "Funkcionalnosti:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            Text(
              "- Prikaz mape i lokacije korisnika\n"
              "- Vizualizacija minskih polja\n"
              "- Upozorenje u slučaju opasnosti\n"
              "- Detekcija blizine minskih zona",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),

            SizedBox(height: 16),

            Text(
              "Napomena:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),

            SizedBox(height: 8),

            Text(
              "Ova aplikacija služi isključivo u edukativne svrhe i ne smije se koristiti kao jedini izvor "
              "informacija za sigurnosne odluke.",
              style: TextStyle(fontSize: 16),
            ),

            SizedBox(height: 20),

            Text(
              "Autor:",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            Text(
              "Denis Kukuljac, Đendušić Dženis",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}