import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/container_model.dart';
import '../services/database_service.dart';

class MapProvider extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  List<ClothingContainer> _containers = [];
  List<ClothingContainer> get containers => _containers;

  LatLng? _homeLocation;
  LatLng? get homeLocation => _homeLocation;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  bool _useGps = true;
  bool get useGps => _useGps;

  List<LatLng> _routePoints = [];
  List<LatLng> get routePoints => _routePoints;

  MapProvider() {
    _loadSettings();
    _loadContainers();
  }

  Future<void> _loadSettings() async {
    _isDarkMode = (await _dbService.getSetting('dark_mode')) == 'true';
    _useGps = (await _dbService.getSetting('use_gps')) != 'false';
    String? homeLat = await _dbService.getSetting('home_lat');
    String? homeLon = await _dbService.getSetting('home_lon');
    if (homeLat != null && homeLon != null) {
      _homeLocation = LatLng(double.parse(homeLat), double.parse(homeLon));
    }
    notifyListeners();
  }

  Future<void> _loadContainers() async {
    await _dbService.initialLoadIfEmpty();
    _containers = await _dbService.getContainers();
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _dbService.saveSetting('dark_mode', _isDarkMode.toString());
    notifyListeners();
  }

  void toggleGps() {
    _useGps = !_useGps;
    _dbService.saveSetting('use_gps', _useGps.toString());
    notifyListeners();
  }

  void setHomeLocation(LatLng location) {
    _homeLocation = location;
    _dbService.saveSetting('home_lat', location.latitude.toString());
    _dbService.saveSetting('home_lon', location.longitude.toString());
    notifyListeners();
  }

  Future<void> addContainer(ClothingContainer container) async {
    await _dbService.insertContainer(container);
    await _loadContainers();
  }

  Future<void> calculateRoute(LatLng start, LatLng end) async {
    // For a real offline routing, we would need a routing graph.
    // As a lightweight "offline" line, we'll draw a straight line or use a simple OSM routing API
    // when online, and fallback to straight line offline.
    // For this specific task, "as a line on the map" was requested.

    // Simple line for now
    _routePoints = [start, end];
    notifyListeners();
  }

  void clearRoute() {
    _routePoints = [];
    notifyListeners();
  }

  Future<void> updateDataFromWeb() async {
     // This is the placeholder for the scraper logic.
     // For now, it could refetch from OSM or simply notify success.
     await Future.delayed(Duration(seconds: 2));
     await _loadContainers();
     notifyListeners();
  }
}
