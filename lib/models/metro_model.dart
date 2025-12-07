import 'dart:collection';
import 'package:flutter/material.dart';

final Map<String, List<String>> lines = {
  'Line 1': [
    'Helwan', 'Ain Helwan', 'Helwan University', 'Wadi Hof', 'Hadayeq Helwan', 'ElMaasara',
    'Tora ElAsmant', 'Kozzika', 'Tora ElBalad', 'Sakanat ElMaadi', 'Maadi', 'Hadayeq ElMaadi',
    'Dar ElSalam', 'ElZahraa', 'Mar Girgis', 'ElMalek E-Saleh', 'Sayeda Zeinab',
    'Saad Zaghloul', 'Sadat', 'Gamal Abdel Nasser', 'Ahmed Orabi', 'AlShohadaa',
    'Ghamra', 'ElDemerdash', 'Manshiet El Sadr', 'Kobri El Qobba',
    'Hammamat El Qobba', 'Saray El Qobba', 'Hadayeq ElZeitoun', 'Helmeyet ElZeitoun',
    'ElMatareyya', 'Ain Shams', 'Ezbet ElNakhl', 'ElMarg', 'New ElMarg'
  ],
  'Line 2': [
    'Shubra ElKheima', 'Kolleyet ElZeraa', 'ElMazalat', 'Khalafawy', 'Saint Teresa',
    'Rod ElFarag', 'Masarra', 'AlShohadaa', 'Attaba', 'Mohamed Naguib', 'Sadat',
    'Opera', 'Dokki', 'El Bohoth', 'Cairo University', 'Faisal', 'Giza',
    'Omm ElMasryeen', 'Saqyet Mekki', 'El Monib'
  ],
  'Line 3': [
    'Adly Mansour', 'El Haykesteb', 'Omar Ibn El Khattab', 'Qobaa', 'Hesham Barakat',
    'ElNozha', 'Nadi ElShams', 'Alf Maskan', 'Heliopolis Square', 'Haroun',
    'El Ahram', 'Koleyet El Banat', 'Stadium', 'Fair Zone', 'Abbasiya', 'Abdou Pasha',
    'El Geish', 'Bab El Shaaria', 'Attaba', 'Nasser', 'Maspero', 'Safaa Hegazi',
    'Kit Kat', 'El Tawfikia', 'Wadi El Nile', 'Gamaet El Dowal',
    'Bulaq Dakrour', 'Cairo University'
  ],
  'Line 4': [
    'Kit Kat', 'Sudan', 'Imbaba', 'El Bohy', 'Al Qawmeyya', 'Ring Road',
    'Rod El Farag'
  ]
};

Map<String, Set<String>> buildGraph() {
  Map<String, Set<String>> graph = {};
  lines.forEach((line, stations) {
    for (int i = 0; i < stations.length; i++) {
      graph.putIfAbsent(stations[i], () => {});
      if (i > 0) {
        graph[stations[i]]!.add(stations[i - 1]);
        graph[stations[i - 1]]!.add(stations[i]);
      }
    }
  });
  return graph;
}

List<String> bfsPath(String start, String end) {
  Map<String, String?> parent = {};
  Queue<String> queue = Queue();
  Set<String> visited = {};

  queue.add(start);
  visited.add(start);
  parent[start] = null;

  Map<String, Set<String>> graph = buildGraph();

  while (queue.isNotEmpty) {
    String current = queue.removeFirst();
    if (current == end) break;
    for (String neighbor in graph[current] ?? {}) {
      if (!visited.contains(neighbor)) {
        visited.add(neighbor);
        parent[neighbor] = current;
        queue.add(neighbor);
      }
    }
  }

  List<String> result = [];
  String? cur = end;
  while (cur != null) {
    result.add(cur);
    cur = parent[cur];
  }
  return result.reversed.toList();
}

String getLineForStation(String station) {
  for (var entry in lines.entries) {
    if (entry.value.contains(station)) {
      return entry.key;
    }
  }
  return 'Unknown Line';
}

Color getLineColor(String line) {
  switch (line) {
    case 'Line 1':
      return Colors.red;
    case 'Line 2':
      return Colors.blue;
    case 'Line 3':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

List<String> getTransferStations(List<String> path) {
  List<String> transfers = [];
  String? currentLine;

  for (int i = 0; i < path.length; i++) {
    String station = path[i];
    String stationLine = getLineForStation(station);

    if (i == 0) {
      currentLine = stationLine;
    } else if (stationLine != currentLine) {
      transfers.add(path[i - 1]);
      currentLine = stationLine;
    }
  }
  return transfers;
}
