import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';
import 'package:geolocator/geolocator.dart';
import '../models/container_model.dart';
import '../widgets/add_container_dialog.dart';
import '../widgets/container_details_bottom_sheet.dart';
import '../widgets/search_bar.dart';

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late final AnimatedMapController _mapController;
  LatLng _currentLocation = LatLng(51.0504, 13.7373); // Dresden Center
  double _currentRotation = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _mapController = AnimatedMapController(vsync: this);
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _isLoading = false);
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _isLoading = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _isLoading = false);
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _currentLocation = LatLng(position.latitude, position.longitude);
      _isLoading = false;
    });

    _mapController.animateTo(dest: _currentLocation, zoom: 15);
  }

  @override
  Widget build(BuildContext context) {
    final mapProvider = Provider.of<MapProvider>(context);
    final isDark = mapProvider.isDarkMode;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController.mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 13,
              onTap: (tapPosition, point) {
                // Potential for adding a container via long press
              },
              onLongPress: (tapPosition, point) {
                _showAddContainerDialog(point);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: isDark
                  ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                  : 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: ['a', 'b', 'c'],
                userAgentPackageName: 'de.dresden.altkleider_map',
              ),
                if (mapProvider.routePoints.isNotEmpty)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: mapProvider.routePoints,
                        color: Colors.blue,
                        strokeWidth: 5,
                      ),
                    ],
                  ),
              MarkerLayer(
                markers: [
                  if (mapProvider.useGps)
                    Marker(
                      point: _currentLocation,
                      width: 40,
                      height: 40,
                      child: Icon(Icons.my_location, color: Colors.blue, size: 30),
                    ),
                  if (mapProvider.homeLocation != null)
                    Marker(
                      point: mapProvider.homeLocation!,
                      width: 40,
                      height: 40,
                      child: Icon(Icons.home, color: Colors.red, size: 30),
                    ),
                  ...mapProvider.containers.map((container) => Marker(
                        point: LatLng(container.lat, container.lon),
                        width: 30,
                        height: 30,
                        child: GestureDetector(
                          onTap: () => _showContainerDetails(container),
                          child: Icon(
                            container.isFreeClothing ? Icons.volunteer_activism : Icons.delete,
                            color: container.isFreeClothing ? Colors.green : (container.isUserAdded ? Colors.orange : Colors.blueGrey),
                            size: 25,
                          ),
                        ),
                      )),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  CustomSearchBar(
                    onAddressSelected: (lat, lon) {
                      _mapController.animateTo(dest: LatLng(lat, lon), zoom: 16);
                    },
                    onHomeSelected: () {
                      if (mapProvider.homeLocation != null) {
                        _mapController.animateTo(dest: mapProvider.homeLocation!, zoom: 16);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: 'gps',
                  mini: true,
                  onPressed: _determinePosition,
                  child: Icon(Icons.gps_fixed),
                  backgroundColor: mapProvider.isDarkMode ? Colors.grey[800] : Colors.white,
                  foregroundColor: Colors.blue,
                ),
                SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'rotate',
                  mini: true,
                  onPressed: () {
                    _mapController.animatedRotateTo(0.0);
                  },
                  child: Icon(Icons.north),
                  backgroundColor: mapProvider.isDarkMode ? Colors.grey[800] : Colors.white,
                  foregroundColor: Colors.red,
                ),
                SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'darkmode',
                  mini: true,
                  onPressed: mapProvider.toggleDarkMode,
                  child: Icon(mapProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
                  backgroundColor: mapProvider.isDarkMode ? Colors.grey[800] : Colors.white,
                  foregroundColor: mapProvider.isDarkMode ? Colors.yellow : Colors.indigo,
                ),
                SizedBox(height: 10),
                FloatingActionButton(
                  heroTag: 'update',
                  mini: true,
                  onPressed: () async {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Daten werden aktualisiert...')));
                    await mapProvider.updateDataFromWeb();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update abgeschlossen.')));
                  },
                  child: Icon(Icons.refresh),
                  backgroundColor: mapProvider.isDarkMode ? Colors.grey[800] : Colors.white,
                  foregroundColor: Colors.green,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showContainerDetails(ClothingContainer container) {
    final mapProvider = Provider.of<MapProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      builder: (context) => ContainerDetailsBottomSheet(
        container: container,
        onPlanRoute: () {
          mapProvider.calculateRoute(_currentLocation, LatLng(container.lat, container.lon));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showAddContainerDialog(LatLng point) {
     showDialog(
      context: context,
      builder: (context) => AddContainerDialog(
        point: point,
        onAdded: (container) {
          Provider.of<MapProvider>(context, listen: false).addContainer(container);
        },
      ),
    );
  }
}
