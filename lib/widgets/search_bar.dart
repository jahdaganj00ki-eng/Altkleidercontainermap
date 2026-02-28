import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/map_provider.dart';

class CustomSearchBar extends StatefulWidget {
  final Function(double lat, double lon) onAddressSelected;
  final VoidCallback onHomeSelected;

  CustomSearchBar({required this.onAddressSelected, required this.onHomeSelected});

  @override
  _CustomSearchBarState createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  void _searchAddress() async {
    final query = _searchController.text;
    if (query.isEmpty) return;

    setState(() => _isSearching = true);

    try {
      // In real life we might want to restrict this to Dresden
      List<Location> locations = await locationFromAddress(query + ", Dresden, Deutschland");
      if (locations.isNotEmpty) {
        widget.onAddressSelected(locations.first.latitude, locations.first.longitude);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Adresse nicht gefunden')),
      );
    } finally {
      setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapProvider = Provider.of<MapProvider>(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: mapProvider.isDarkMode ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Adresse suchen...',
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _searchAddress(),
            ),
          ),
          IconButton(
            icon: _isSearching ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(Icons.search),
            onPressed: _searchAddress,
          ),
          VerticalDivider(width: 1),
          IconButton(
            icon: Icon(Icons.home, color: Colors.red),
            onPressed: () {
               if (mapProvider.homeLocation == null) {
                  _showSetHomePrompt();
               } else {
                 widget.onHomeSelected();
               }
            },
          ),
        ],
      ),
    );
  }

  void _showSetHomePrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Heimatort festlegen'),
        content: Text('Möchten Sie Ihren aktuellen Suchbegriff als Heimatort festlegen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Abbrechen')),
          TextButton(
            onPressed: () async {
              try {
                List<Location> locations = await locationFromAddress(_searchController.text + ", Dresden");
                if (locations.isNotEmpty) {
                   Provider.of<MapProvider>(context, listen: false).setHomeLocation(LatLng(locations.first.latitude, locations.first.longitude));
                   Navigator.pop(context);
                }
              } catch (e) {
                Navigator.pop(context);
              }
            },
            child: Text('Speichern')
          ),
        ],
      ),
    );
  }
}
