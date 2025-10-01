import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:oont_home_task/domain/models/delivery.dart';

class PdfReportService {
  static String _statusToString(DeliveryStatus status) => status.label;

  static Future<File> generateCompletedDeliveriesReport(
    List<Delivery> deliveries,
  ) async {
    final completedDeliveries = deliveries
        .where((d) => d.status == DeliveryStatus.completed)
        .toList();

    final pdf = Document();

    pdf.addPage(
      MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const EdgeInsets.all(32),
        build: (Context context) {
          return [
            Header(
              level: 0,
              child: Text(
                'Completed Deliveries Report',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Generated on: ${DateTime.now().toString().split(' ')[0]}',
              style: TextStyle(fontSize: 12, color: PdfColors.grey600),
            ),
            SizedBox(height: 20),
            Table(
              border: TableBorder.all(),
              columnWidths: {
                0: const FixedColumnWidth(80), // ID
                1: const FixedColumnWidth(120), // Customer
                2: const FixedColumnWidth(100), // Start Time
                3: const FixedColumnWidth(100), // End Time
                4: const FixedColumnWidth(80), // Duration
              },
              children: [
                // Header row
                TableRow(
                  decoration: const BoxDecoration(color: PdfColors.grey200),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'ID',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Customer',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Start Time',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'End Time',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Duration',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                //Calculate duration for each delivery
                ...completedDeliveries.map((delivery) {
                  final startEvent = delivery.events.firstWhere(
                    (e) =>
                        e.status == _statusToString(DeliveryStatus.inProgress),
                    orElse: () => delivery.events.first,
                  );
                  final endEvent = delivery.events.lastWhere(
                    (e) =>
                        e.status == _statusToString(DeliveryStatus.completed),
                    orElse: () => delivery.events.last,
                  );

                  final startTime = DateTime.tryParse(startEvent.atIso);
                  final endTime = DateTime.tryParse(endEvent.atIso);
                  final duration = startTime != null && endTime != null
                      ? endTime.difference(startTime)
                      : null;

                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(delivery.id),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(delivery.customerName),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          startTime?.toString().split('.')[0] ?? 'N/A',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          endTime?.toString().split('.')[0] ?? 'N/A',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          duration != null ? '${duration.inMinutes}m' : 'N/A',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
            SizedBox(height: 20),
            Text(
              'Total completed deliveries: ${completedDeliveries.length}',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ];
        },
      ),
    );

    // Create file
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/completed_deliveries_report.pdf');
    await file.writeAsBytes(await pdf.save());

    return file;
  }
}
