import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:dartx/dartx.dart';
import '../models/metro_model.dart';
import '../views/station_details_screen.dart';

class HomeController extends GetxController {
  // Reactive state variables for route info
  final startStation = Rx<String?>(null);
  final endStation = Rx<String?>(null);
  final path = Rx<List<String>?>(null);
  final stationCount = Rx<int?>(null);
  final fare = Rx<int?>(null);
  final timeMinutes = Rx<int?>(null);
  final transferStations = Rx<List<String>?>(null);
  final showRouteInfo = RxBool(false);

  // Controllers and ValueNotifiers for the input fields - This is the stable way
  final TextEditingController searchController = TextEditingController();
  final TextEditingController startControl = TextEditingController();
  final TextEditingController endControl = TextEditingController();
  final enable = ValueNotifier<bool>(false);
  final enable2 = ValueNotifier<bool>(false);

  var searchHistory = <String, String>{};

  final Map<String, List<double>> stationCoordinates = {
    // Station coordinates...
    'Helwan': [29.84889, 31.33417],
    'Ain Helwan': [29.86278, 31.32500],
    'Helwan University': [29.86889, 31.32028],
    'Wadi Hof': [29.87944, 31.31333],
    'Hadayeq Helwan': [29.89722, 31.30417],
    'ElMaasara': [29.90611, 31.29972],
    'Tora ElAsmant': [29.92583, 31.28556],
    'Kozzika': [29.93611, 31.28167],
    'Tora ElBalad': [29.94639, 31.27389],
    'Sakanat ElMaadi': [29.95278, 31.26333],
    'Maadi': [29.95972, 31.25806],
    'Hadayeq ElMaadi': [29.96944, 31.25056],
    'Dar ElSalam': [29.98278, 31.24222],
    'ElZahraa': [29.99528, 31.23278],
    'Mar Girgis': [30.00583, 31.22944],
    'ElMalek E-Saleh': [30.01694, 31.23167],
    'Sayeda Zeinab': [30.02917, 31.23528],
    'Saad Zaghloul': [30.03667, 31.23806],
    'Sadat': [30.04444, 31.23556],
    'Gamal Abdel Nasser': [30.05278, 31.23889],
    'Ahmed Orabi': [30.05750, 31.24250],
    'AlShohadaa': [30.06278, 31.24611],
    'Ghamra': [30.06889, 31.26472],
    'ElDemerdash': [30.07722, 31.27778],
    'Manshiet El Sadr': [30.08222, 31.28889],
    'Kobri El Qobba': [30.08806, 31.29333],
    'Hammamat El Qobba': [30.08917, 31.29833],
    'Saray El Qobba': [30.09806, 31.30556],
    'Hadayeq ElZeitoun': [30.10472, 31.31000],
    'Helmeyet ElZeitoun': [30.11444, 31.31444],
    'ElMatareyya': [30.12194, 31.31444],
    'Ain Shams': [30.13111, 31.31806],
    'Ezbet ElNakhl': [30.13806, 31.32444],
    'ElMarg': [30.15222, 31.33556],
    'New ElMarg': [30.16333, 31.33833],
    'Shubra ElKheima': [30.12250, 31.24528],
    'Kolleyet ElZeraa': [30.11389, 31.24861],
    'ElMazalat': [30.10500, 31.24667],
    'Khalafawy': [30.09806, 31.24528],
    'Saint Teresa': [30.08833, 31.24556],
    'Rod ElFarag': [30.08056, 31.24444],
    'Masarra': [30.07000, 31.24500],
    'Attaba': [30.05250, 31.24694],
    'Mohamed Naguib': [30.04528, 31.24972],
    'Opera': [30.04194, 31.25861],
    'Dokki': [30.03833, 31.25639],
    'El Bohoth': [30.03583, 31.20028],
    'Cairo University': [30.02611, 31.20111],
    'Faisal': [30.01722, 31.20389],
    'Giza': [30.01056, 31.20722],
    'Omm ElMasryeen': [30.00528, 31.20806],
    'Saqyet Mekki': [29.99556, 31.20861],
    'El Monib': [29.98139, 31.21278],
    'Adly Mansour': [30.09472, 31.30472],
    'El Haykestep': [30.08722, 31.30278],
    'Omar Ibn El Khattab': [30.07778, 31.29889],
    'Qubbah': [30.06944, 31.29556],
    'Hikestep': [30.06000, 31.29222],
    'El Nozha': [30.09111, 31.33889],
    'Nadi El Shams': [30.09861, 31.34472],
    'Alf Maskan': [30.10639, 31.35139],
    'Heliopolis': [30.11583, 31.35861],
    'Haroun': [30.12500, 31.36528],
    'Al Ahram': [30.13389, 31.37222],
    'Koleyet El Banat': [30.14222, 31.37889],
    'Cairo Stadium': [30.07083, 31.30778],
    'Fair Zone': [30.06250, 31.31250],
    'Abbassia': [30.06722, 31.27917],
    'Abdou Pasha': [30.07278, 31.26889],
    'El Geish': [30.07889, 31.25833],
    'Bab El Shaaria': [30.05111, 31.25333],
    'Gamal Abd El Nasser': [30.05278, 31.23889],
    'Maspero': [30.05806, 31.23000],
    'Safaa Hegazy': [30.06361, 31.22139],
    'Kit Kat': [30.06917, 31.21278],
    'Sudan Street': [30.07500, 31.20389],
    'Imbaba': [30.08083, 31.19500],
  };

  void setStartStation(String station) {
    startStation.value = station.isEmpty ? null : station;
    clearRouteInfo();
  }

  void setEndStation(String station) {
    endStation.value = station.isEmpty ? null : station;
    clearRouteInfo();
  }

  Future<Position?> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Location Error', 'Location services are disabled.');
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Location Error', 'Location permissions are denied');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar('Location Error', 'Location permissions are permanently denied, we cannot request permissions.');
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  void calculateRoute() {
    if (startStation.value == null || endStation.value == null) {
      Get.snackbar('Error', 'Please select both start and end stations');
      return;
    }

    final result = bfsPath(startStation.value!, endStation.value!);
    path.value = result;
    stationCount.value = path.value!.length - 1;
    fare.value = startStation.value == endStation.value
        ? 0
        : stationCount.value! <= 9
        ? 8
        : stationCount.value! <= 16
        ? 10
        : stationCount.value! <= 23
        ? 15
        : 20;
    timeMinutes.value = stationCount.value! * 2;
    transferStations.value = getTransferStations(path.value!);
    showRouteInfo.value = true;
  }

  void navigateToDetails(BuildContext context) {
    if (path.value == null) {
      Get.snackbar('Error', 'Please calculate route first');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StationsDetailsScreen(
          path: path.value!,
          transferStations: transferStations.value!,
        ),
      ),
    );
  }

  void clearRouteInfo() {
    path.value = null;
    stationCount.value = null;
    fare.value = null;
    timeMinutes.value = null;
    transferStations.value = null;
    showRouteInfo.value = false;
  }

  void findNearestStation() async {
    final pos = await determinePosition();
    if (pos == null) return;

    final nearest = stationCoordinates.entries.minBy((entry) =>
        Geolocator.distanceBetween(
          entry.value[0],
          entry.value[1],
          pos.latitude,
          pos.longitude,
        ));

    if (nearest != null) {
      startControl.text = nearest.key;
      setStartStation(nearest.key);
      enable.value = true;
      Get.snackbar(
        "Nearest Station",
        'The nearest station to you is ${nearest.key}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
