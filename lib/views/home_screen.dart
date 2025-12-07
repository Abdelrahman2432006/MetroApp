import 'package:dartx/dartx.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geocoding/geocoding.dart';
import '../controllers/home_controller.dart';
import '../models/metro_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(Icons.menu, color: Colors.white),
        ),
        title: const Text(
          'Metro App',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search, color: Colors.white),
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Welcome To Egyptian Metro',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildStationAutocomplete(
                      'Start Station',
                      (value) => controller.setStartStation(value),
                      controller.startControl,
                      controller.enable,
                    ),
                    const SizedBox(height: 20),
                    _buildStationAutocomplete(
                      'End Station',
                      (value) => controller.setEndStation(value),
                      controller.endControl,
                      controller.enable2,
                    ),
                    const SizedBox(height: 20),
                    // Reverted to ValueListenableBuilder for stable button logic
                    ValueListenableBuilder<bool>(
                        valueListenable: controller.enable,
                        builder: (context, enableValue, child) {
                          return ValueListenableBuilder<bool>(
                              valueListenable: controller.enable2,
                              builder: (context, enable2Value, child) {
                                return ElevatedButton(
                                  onPressed: enableValue && enable2Value
                                      ? controller.calculateRoute
                                      : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent,
                                    minimumSize: const Size(double.infinity, 50),
                                  ),
                                  child: const Text(
                                    "Calculate Route",
                                    style: TextStyle(color: Colors.white, fontSize: 18),
                                  ),
                                );
                              });
                        })
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Obx is perfect for showing/hiding results
            Obx(() {
              if (controller.showRouteInfo.value && controller.path.value != null) {
                return Column(
                  children: [
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildStationInfo('From', controller.startStation.value!),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                                  child: Icon(Icons.arrow_forward, color: Colors.blue),
                                ),
                                _buildStationInfo('To', controller.endStation.value!),
                              ],
                            ),
                            const Divider(height: 30),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildInfoItem(Icons.train, '${controller.stationCount.value} Stations'),
                                _buildInfoItem(Icons.attach_money, '${controller.fare.value} EGP'),
                                _buildInfoItem(Icons.access_time, '${controller.timeMinutes.value} min'),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: controller.startStation.value != controller.endStation.value
                                  ? () => controller.navigateToDetails(context)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'More Details',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (controller.transferStations.value != null && controller.transferStations.value!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Card(
                          elevation: 4,
                          color: Colors.orange[50],
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Transfer Stations',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...controller.transferStations.value!.map(
                                      (station) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.transfer_within_a_station,
                                          color: Colors.orange,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            station,
                                            style: const TextStyle(fontSize: 16),
                                          ),
                                        ),
                                        Chip(
                                          label: Text(getLineForStation(station)),
                                          backgroundColor: Colors.orange[100],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              } else {
                return const SizedBox.shrink();
              }
            }),
            const Divider(),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                  ),
                  onPressed: controller.findNearestStation,
                  child: const Text(
                    'Nearest Station',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller.searchController,
              onSubmitted: (value) async {
                if (value.isEmpty) return;
                try {
                  final locations = await locationFromAddress(value);
                  if (locations.isEmpty) {
                    Get.snackbar('Error', 'Could not find address');
                    return;
                  }

                  final nearest = controller.stationCoordinates.entries.minBy((entry) =>
                      Geolocator.distanceBetween(
                        entry.value[0],
                        entry.value[1],
                        locations.first.latitude,
                        locations.first.longitude,
                      ));

                  if (nearest != null) {
                    controller.endControl.text = nearest.key;
                    controller.setEndStation(nearest.key);
                    controller.enable2.value = true; // Make sure to enable the button
                    Get.snackbar(
                      "Result",
                      'The nearest station to the address is ${nearest.key}',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                } catch (e) {
                  Get.snackbar('Error', 'An error occurred while searching for the address.');
                }
              },
              decoration: InputDecoration(
                hintText: 'Search for Station by Address',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    // You can manually trigger the onSubmitted logic here if needed
                  },
                ),
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStationAutocomplete(
      String hint,
      ValueChanged<String> onSelected,
      TextEditingController textController,
      ValueNotifier<bool> enableNotifier) {
    List<String> allStations = [];
    lines.forEach((line, stations) => allStations.addAll(stations));

    return Autocomplete<String>(
      optionsBuilder: (textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          if (enableNotifier.value) {
            enableNotifier.value = false;
            onSelected('');
          }
          return const Iterable<String>.empty();
        }
        if (!enableNotifier.value) {
          enableNotifier.value = true;
        }
        return allStations.where((station) =>
            station.toLowerCase().contains(textEditingValue.text.toLowerCase()));
      },
      onSelected: (selected) {
        textController.text = selected;
        onSelected(selected);
        if (!enableNotifier.value) {
          enableNotifier.value = true;
        }
      },
      fieldViewBuilder: (context, fieldTextController, focusNode, onEditingComplete) {
        // Sync controller from parent to this field
        if (textController.text.isNotEmpty && fieldTextController.text.isEmpty) {
          fieldTextController.text = textController.text;
          enableNotifier.value = true;
        }

        fieldTextController.addListener(() {
          if (textController.text != fieldTextController.text) {
            textController.text = fieldTextController.text;
          }
          if (fieldTextController.text.isEmpty) {
            if (enableNotifier.value) {
              enableNotifier.value = false;
              onSelected('');
            }
          }
        });

        return TextField(
          controller: fieldTextController,
          focusNode: focusNode,
          onEditingComplete: onEditingComplete,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: IconButton(
              onPressed: () async {
                final stationName = fieldTextController.text;
                if (stationName.isEmpty) return;
                final url = Uri.parse(
                  "geo:0,0?q=station metro+$stationName",
                );
                if (!await launchUrl(url)) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not launch map')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.map),
            ),
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStationInfo(String title, String stationName) {
    return Expanded(
      child: Column(
        crossAxisAlignment: title == 'From' ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: title == 'From' ? Alignment.centerLeft : Alignment.centerRight,
            child: Text(
              stationName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: title == 'From' ? Alignment.centerLeft : Alignment.centerRight,
            child: Text(
              getLineForStation(stationName),
              style: TextStyle(
                color: getLineColor(
                  getLineForStation(stationName),
                ),
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }
}
