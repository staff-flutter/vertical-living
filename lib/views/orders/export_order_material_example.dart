// Example usage of ExportOrderMaterialPage
// 
// To navigate to the export order material page from any widget:

import 'package:flutter/material.dart';
import 'package:vertical_living/views/orders/export_order_material_page.dart';

class ExampleUsage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Example Usage')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Navigate to export order material page
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ExportOrderMaterialPage(
                  projectId: 'your_project_id_here',
                  orderItemId: 'your_order_item_id_here', 
                  organizationId: 'your_organization_id_here',
                ),
              ),
            );
          },
          child: Text('View Export Order Material'),
        ),
      ),
    );
  }
}

// The page will:
// 1. Fetch order details using GET /api/commonorder/:id/:orderItemId/getsingleorderedItem
// 2. Display order information, sub items, shop details, delivery details, and images
// 3. Provide "Send to Procurement" button that calls PUT /api/commonorder/:id/:orderItemId/:organizationId/senttoprocurement
// 4. Provide "Generate and Save PDF" button that calls the PDF generation API
// 5. Show View PDF and Download buttons when PDF is available
// 6. Responsive design that adapts to different screen sizes and orientations