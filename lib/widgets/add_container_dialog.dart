import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/container_model.dart';

class AddContainerDialog extends StatefulWidget {
  final LatLng point;
  final Function(ClothingContainer) onAdded;

  AddContainerDialog({required this.point, required this.onAdded});

  @override
  _AddContainerDialogState createState() => _AddContainerDialogState();
}

class _AddContainerDialogState extends State<AddContainerDialog> {
  final _operatorController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isFreeClothing = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Neuen Ort hinzufügen'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(controller: _operatorController, decoration: InputDecoration(labelText: 'Anbieter/Betreiber')),
            TextField(controller: _addressController, decoration: InputDecoration(labelText: 'Adresse')),
            TextField(controller: _descriptionController, decoration: InputDecoration(labelText: 'Beschreibung')),
            SwitchListTile(
              title: Text('Kostenlose Kleidung?'),
              value: _isFreeClothing,
              onChanged: (v) => setState(() => _isFreeClothing = v)
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Abbrechen')),
        ElevatedButton(
          onPressed: () {
            final container = ClothingContainer(
              lat: widget.point.latitude,
              lon: widget.point.longitude,
              operator: _operatorController.text,
              description: _descriptionController.text,
              address: _addressController.text,
              isFreeClothing: _isFreeClothing,
              isUserAdded: true,
            );
            widget.onAdded(container);
            Navigator.pop(context);
          },
          child: Text('Speichern'),
        ),
      ],
    );
  }
}
