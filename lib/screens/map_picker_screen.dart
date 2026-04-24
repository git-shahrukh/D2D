import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';

class MapPickerScreen extends StatefulWidget {
  final Function(double lat, double lng, String address) onSelect;

  const MapPickerScreen({super.key, required this.onSelect});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng selectedLocation = LatLng(15.2993, 74.1240);
  String address = "";

  Future<void> getAddress(LatLng pos) async {
    final placemarks =
        await placemarkFromCoordinates(pos.latitude, pos.longitude);

    final place = placemarks.first;

    setState(() {
      address =
          "${place.name}, ${place.locality}, ${place.administrativeArea}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Location")),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: selectedLocation,
              initialZoom: 14,
              onTap: (tapPosition, point) {
                setState(() => selectedLocation = point);
                getAddress(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.d2d_app',
              ),

              MarkerLayer(
                markers: [
                  Marker(
                    point: selectedLocation,
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        // optional drag simulation
                      },
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              child: const Text("Confirm Location"),
              onPressed: () {
                widget.onSelect(
                  selectedLocation.latitude,
                  selectedLocation.longitude,
                  address,
                );
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}