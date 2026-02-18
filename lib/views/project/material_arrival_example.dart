import 'package:flutter/material.dart';
import 'material_arrival_detail_page.dart';

// Example usage of MaterialArrivalDetailPage
class MaterialArrivalExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Material Arrival Example')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Example data structure based on your API response
            final sampleData = {
              "materialArrivalList": [
                {
                  "materialArrivalDeptNumber": "MAT-ARV-bd1-2025-006",
                  "subItems": [
                    {
                      "subItemName": "order material 01",
                      "refId": "MAT-1",
                      "orderedQuantity": 12,
                      "unit": "sheet",
                      "arrivedQuantity": 0,
                      "images": [],
                      "isVerified": false,
                      "_id": "69410943fefcf959361d72d5"
                    }
                  ]
                }
              ]
            };
            
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MaterialArrivalDetailPage(
                  arrivalData: sampleData,
                  projectId: "your-project-id",
                ),
              ),
            );
          },
          child: Text('Open Material Arrival Details'),
        ),
      ),
    );
  }
}