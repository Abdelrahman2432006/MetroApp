import 'package:flutter/material.dart';
import '../models/metro_model.dart';

class StationsDetailsScreen extends StatelessWidget {
  final List<String> path;
  final List<String> transferStations;

  const StationsDetailsScreen({
    super.key,
    required this.path,
    required this.transferStations,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Details'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: path.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final station = path[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: getLineColor(getLineForStation(station)),
              child: const Icon(Icons.train, color: Colors.white),
            ),
            title: Text(station, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(getLineForStation(station)),
            trailing: index == 0
                ? Chip(
              label: const Text('Start', style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.green,
            )
                : index == path.length - 1
                ? Chip(
              label: const Text('End', style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.red,
            )
                : transferStations.contains(station)
                ? Chip(
              label: const Text('Transfer', style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.orange,
            )
                : null,
          );
        },
      ),
    );
  }
}
