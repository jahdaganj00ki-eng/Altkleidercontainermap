import 'package:flutter/material.dart';
import '../models/container_model.dart';

class ContainerDetailsBottomSheet extends StatelessWidget {
  final ClothingContainer container;
  final VoidCallback onPlanRoute;

  ContainerDetailsBottomSheet({required this.container, required this.onPlanRoute});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(container.isFreeClothing ? Icons.volunteer_activism : Icons.delete,
                color: container.isFreeClothing ? Colors.green : Colors.blueGrey, size: 40),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(container.operator, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    if (container.address.isNotEmpty) Text(container.address),
                  ],
                ),
              ),
            ],
          ),
          Divider(),
          if (container.description.isNotEmpty) ...[
            Text('Details:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(container.description),
            SizedBox(height: 15),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPlanRoute,
              icon: Icon(Icons.directions),
              label: Text('Route planen'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
