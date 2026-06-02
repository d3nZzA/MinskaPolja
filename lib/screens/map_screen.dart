import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/alert_model.dart';
import '../services/alert_service.dart';
import '../services/notification_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  //kontrola kamere
  final MapController mapController = MapController();

  LatLng? currentLocation;

  //minska polja
  List<Polygon> minePolygons = [];

  // 🇧🇦 granice BiH
  List<Polygon> bihBorders = [];

  bool alertShown = false;

  double nearestDistance = 0;

  String dangerStatus = "SIGURNO";

  //ruta korisnika
  List<LatLng> routePoints = [];

  StreamSubscription<Position>? positionStream;

  //aktivna mapa
  String currentMapUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  @override
  void initState() {
    super.initState();

    currentLocation = LatLng(43.8563, 18.4131);

    loadGeoJson();

    // 🇧🇦 učitaj granice BiH
    loadBihBorders();

    startLiveTracking();
  }

  @override
  void dispose() {
    positionStream?.cancel();
    super.dispose();
  }

  //LIVE GPS TRACKING
  void startLiveTracking() async {

    await Geolocator.requestPermission();

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.best,
      distanceFilter: 2,
    );

    positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {

      LatLng newLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {

        currentLocation = newLocation;

        // dodaj tačku rute
        routePoints.add(newLocation);
      });

      //kamera prati korisnika
      mapController.move(newLocation, 17);

      checkDanger();

      findNearestMine();
    });
  }

  //učitaj minska polja
  Future<void> loadGeoJson() async {

    final String data =
        await rootBundle.loadString('assets/mine_polja.geojson');

    final geojson = jsonDecode(data);

    List<Polygon> polygons = [];

    for (var feature in geojson['features']) {

      var geometry = feature['geometry'];

      //Polygon
      if (geometry['type'] == 'Polygon') {

        var coords = geometry['coordinates'][0];

        List<LatLng> points = coords
            .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
            .toList();

        polygons.add(
          Polygon(
            points: points,
            color: Colors.red.withOpacity(0.4),
            borderColor: Colors.red,
            borderStrokeWidth: 2,
          ),
        );
      }

      //MultiPolygon
      else if (geometry['type'] == 'MultiPolygon') {

        for (var polygonPart in geometry['coordinates']) {

          var coords = polygonPart[0];

          List<LatLng> points = coords
              .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
              .toList();

          polygons.add(
            Polygon(
              points: points,
              color: Colors.red.withOpacity(0.4),
              borderColor: Colors.red,
              borderStrokeWidth: 2,
            ),
          );
        }
      }
    }

    setState(() {
      minePolygons = polygons;
    });

    checkDanger();

    findNearestMine();
  }

  // 🇧🇦 učitaj granice BiH
  Future<void> loadBihBorders() async {

    //prvi layer
    final String data1 =
        await rootBundle.loadString('assets/bih_granice.geojson');

    //drugi layer
    final String data2 =
        await rootBundle.loadString('assets/bih_granice2.geojson');

    List<Polygon> polygons = [];

    //helper funkcija
    void parseGeoJson(String data) {

      final geojson = jsonDecode(data);

      for (var feature in geojson['features']) {

        var geometry = feature['geometry'];

        //Polygon
        if (geometry['type'] == 'Polygon') {

          var coords = geometry['coordinates'][0];

          List<LatLng> points = coords
              .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
              .toList();

          polygons.add(
            Polygon(
              points: points,
              color: Colors.transparent,
              borderColor: Colors.white,
              borderStrokeWidth: 3,
            ),
          );
        }

        //MultiPolygon
        else if (geometry['type'] == 'MultiPolygon') {

          for (var polygonPart in geometry['coordinates']) {

            var coords = polygonPart[0];

            List<LatLng> points = coords
                .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
                .toList();

            polygons.add(
              Polygon(
                points: points,
                color: Colors.transparent,
                borderColor: Colors.white,
                borderStrokeWidth: 3,
              ),
            );
          }
        }
      }
    }

  
    parseGeoJson(data1);
    parseGeoJson(data2);

    setState(() {
      bihBorders = polygons;
    });
  }

  //POINT IN POLYGON
  bool isPointInPolygon(LatLng point, List<LatLng> polygon) {

    int intersectCount = 0;

    for (int j = 0; j < polygon.length - 1; j++) {

      if (((polygon[j].latitude > point.latitude) !=
              (polygon[j + 1].latitude > point.latitude)) &&
          (point.longitude <
              (polygon[j + 1].longitude - polygon[j].longitude) *
                      (point.latitude - polygon[j].latitude) /
                      (polygon[j + 1].latitude - polygon[j].latitude) +
                  polygon[j].longitude)) {

        intersectCount++;
      }
    }

    return (intersectCount % 2) == 1;
  }

  //Danger detection
  void checkDanger() {

    if (currentLocation == null) return;

    bool insideDanger = false;

    for (var polygon in minePolygons) {

      if (isPointInPolygon(currentLocation!, polygon.points)) {

        insideDanger = true;

        if (!alertShown) {

          alertShown = true;

          setState(() {
            dangerStatus = "OPASNOST";
          });

          showDangerAlert();
        }

        break;
      }
    }

    if (!insideDanger) {
      alertShown = false;
    }
  }

  //udaljenost do mine
  void findNearestMine() {

    if (currentLocation == null || minePolygons.isEmpty) return;

    final Distance distance = Distance();

    double minDistance = double.infinity;

    for (var polygon in minePolygons) {

      for (var point in polygon.points) {

        double currentDistance = distance.as(
          LengthUnit.Meter,
          currentLocation!,
          point,
        );

        if (currentDistance < minDistance) {
          minDistance = currentDistance;
        }
      }
    }

    setState(() {

      nearestDistance = minDistance;

      if (nearestDistance < 50) {

        dangerStatus = "OPASNOST";
      }

      else if (nearestDistance < 200) {

        dangerStatus = "BLIZU OPASNOSTI";
      }

      else {

        dangerStatus = "SIGURNO";
      }
    });
  }

  //alert
  void showDangerAlert() {

    NotificationService.showNotification(
      "OPASNOST!",
      "Nalazite se u minskom području!",
    );

    //dodaj u historiju upozorenja
    AlertService.addAlert(

      AlertModel(
        message: "Nalazite se u minskom području!",
        time: DateTime.now(),
        type: "OPASNOST",

        latitude: currentLocation!.latitude,
        longitude: currentLocation!.longitude,
      ),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title: const Text("OPASNOST!"),

        content: const Text(
          "Nalazite se u minskom području!",
        ),

        actions: [

          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  //status boja
  Color getStatusColor() {

    if (dangerStatus == "OPASNOST") {

      return Colors.red;
    }

    else if (dangerStatus == "BLIZU OPASNOSTI") {

      return Colors.orange;
    }

    else {

      return Colors.green;
    }
  }

  //MAP SWITCHER
  void showMapSelector() {

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,

      builder: (context) {

        return Column(
          mainAxisSize: MainAxisSize.min,

          children: [

            // STANDARD
            ListTile(
              leading: const Icon(Icons.map, color: Colors.white),

              title: const Text(
                "Standard",
                style: TextStyle(color: Colors.white),
              ),

              subtitle: const Text(
                "OpenStreetMap",
                style: TextStyle(color: Colors.grey),
              ),

              onTap: () {

                setState(() {
                  currentMapUrl =
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
                });

                Navigator.pop(context);
              },
            ),

            // 🛰️ SATELLITE
            ListTile(
              leading: const Icon(Icons.satellite, color: Colors.white),

              title: const Text(
                "Satellite",
                style: TextStyle(color: Colors.white),
              ),

              subtitle: const Text(
                "ESRI World Imagery",
                style: TextStyle(color: Colors.grey),
              ),

              onTap: () {

                setState(() {
                  currentMapUrl =
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
                });

                Navigator.pop(context);
              },
            ),

            // TERRAIN
            ListTile(
              leading: const Icon(Icons.terrain, color: Colors.white),

              title: const Text(
                "Terrain",
                style: TextStyle(color: Colors.white),
              ),

              subtitle: const Text(
                "Topographic terrain map",
                style: TextStyle(color: Colors.grey),
              ),

              onTap: () {

                setState(() {
                  currentMapUrl =
                      'https://tile.opentopomap.org/{z}/{x}/{y}.png';
                });

                Navigator.pop(context);
              },
            ),

            // TACTICAL
            ListTile(
              leading: const Icon(Icons.security, color: Colors.white),

              title: const Text(
                "Tactical",
                style: TextStyle(color: Colors.white),
              ),

              subtitle: const Text(
                "Dark tactical navigation",
                style: TextStyle(color: Colors.grey),
              ),

              onTap: () {

                setState(() {
                  currentMapUrl =
                      'https://tiles.stadiamaps.com/tiles/alidade_smooth_dark/{z}/{x}/{y}{r}.png';
                });

                Navigator.pop(context);
              },
            ),

            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    if (currentLocation == null) {

      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Stack(
      children: [

        // MAPA
        FlutterMap(

          mapController: mapController,

          options: MapOptions(
            initialCenter: currentLocation!,
            initialZoom: 17,
          ),

          children: [

            // TILE MAP
            TileLayer(
              urlTemplate: currentMapUrl,
              userAgentPackageName: 'com.minesafe.app',
            ),

            // 🇧🇦 GRANICE BIH
            PolygonLayer(
              polygons: bihBorders,
            ),

            // minska polja
            PolygonLayer(
              polygons: minePolygons,
            ),

            // ruta
            PolylineLayer(
              polylines: [

                Polyline(
                  points: routePoints,
                  strokeWidth: 6,
                  color: Colors.blue,
                ),
              ],
            ),

            //korisnik
            MarkerLayer(
              markers: [

                Marker(
                  point: currentLocation!,
                  width: 50,
                  height: 50,

                  child: const Icon(
                    Icons.my_location,
                    color: Colors.blue,
                    size: 40,
                  ),
                ),
              ],
            ),
          ],
        ),

        // STATUS BAR
        Positioned(
          top: 15,
          left: 15,
          right: 15,

          child: Container(
            padding: const EdgeInsets.all(15),

            decoration: BoxDecoration(
              color: getStatusColor().withOpacity(0.9),
              borderRadius: BorderRadius.circular(15),
            ),

            child: Column(
              children: [

                Text(
                  dangerStatus,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Najbliže minsko polje: ${nearestDistance.toStringAsFixed(0)} m',

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),

        // 📍 DUGMAD
        Positioned(
          bottom: 25,
          right: 20,

          child: Column(
            children: [

              // MAP SWITCHER
              FloatingActionButton(
                heroTag: "mapButton",
                backgroundColor: Colors.black,

                onPressed: showMapSelector,

                child: const Icon(
                  Icons.layers,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 15),

              //GPS BUTTON
              FloatingActionButton(
                heroTag: "gpsButton",
                backgroundColor: Colors.black,

                onPressed: () {

                  if (currentLocation != null) {

                    mapController.move(
                      currentLocation!,
                      17,
                    );
                  }
                },

                child: const Icon(
                  Icons.my_location,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}