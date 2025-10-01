import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oont_home_task/data/services/pdf_report_service.dart';
import 'package:oont_home_task/domain/models/delivery.dart';
import 'package:oont_home_task/presentation/providers.dart';
import 'package:oont_home_task/presentation/delivery_details_page.dart';
import 'package:share_plus/share_plus.dart';

class DeliveriesList extends ConsumerWidget {
  const DeliveriesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deliveriesAsync = ref.watch(deliveriesProvider);
    final isOffline = ref.watch(offlineModeProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('Deliveries List'),
        actions: [
          Row(
            children: [
              const Text('Offline'),
              Switch(
                value: isOffline,
                onChanged: (value) async {
                  ref.read(offlineModeProvider.notifier).set(value);
                  if (!value) {
                    await ref.read(queueProvider.notifier).replay();
                    ref.read(pendingEventsProvider.notifier).clearAll();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Synced queued updates')),
                      );
                    }
                    ref.invalidate(deliveriesProvider);
                  }
                },
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          try {
            final deliveries = await ref.read(deliveriesProvider.future);
            final completedCount = deliveries
                .where((d) => d.status == DeliveryStatus.completed)
                .length;

            if (completedCount == 0) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No completed deliveries to export'),
                  ),
                );
              }
              return;
            }

            if (context.mounted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) =>
                    const Center(child: CircularProgressIndicator()),
              );
            }

            final file =
                await PdfReportService.generateCompletedDeliveriesReport(
                  deliveries,
                );

            if (context.mounted) {
              Navigator.of(context).pop();
            }

            await Share.shareXFiles([
              XFile(file.path),
            ], text: 'Completed Deliveries Report');
          } catch (e) {
            if (context.mounted) {
              // Pop the sheet
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error generating report: $e')),
              );
            }
          }
        },
        tooltip: 'Export PDF Report',
        child: const Icon(Icons.file_download),
      ),
      body: deliveriesAsync.when(
        data: (deliveriesList) => ListView.builder(
          itemCount: deliveriesList.length,
          itemBuilder: (context, index) =>
              DeliveryListItem(delivery: deliveriesList[index]),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      ),
    );
  }
}

class DeliveryListItem extends ConsumerWidget {
  const DeliveryListItem({super.key, required this.delivery});
  final Delivery delivery;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPending = ref
        .watch(pendingEventsProvider)
        .any((pendingEvent) => pendingEvent.deliveryId == delivery.id);
    final pendingForThis = ref
        .watch(pendingEventsProvider)
        .where((pendingEvent) => pendingEvent.deliveryId == delivery.id)
        .toList();
    final hasPendingStart = pendingForThis.any(
      (pendingEvent) =>
          pendingEvent.event.status == DeliveryStatus.inProgress.label,
    );
    final hasPendingComplete = pendingForThis.any(
      (pendingEvent) =>
          pendingEvent.event.status == DeliveryStatus.completed.label,
    );
    final DeliveryStatus effectiveStatus = hasPendingComplete
        ? DeliveryStatus.completed
        : hasPendingStart
        ? DeliveryStatus.inProgress
        : delivery.status;
    return ListTile(
      title: Text('${delivery.id} • ${delivery.customerName}'),
      subtitle: Text(delivery.address),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusChip(status: effectiveStatus),
          if (hasPending) ...[
            const SizedBox(width: 8),
            const Tooltip(
              message: 'Not synced yet',
              child: Icon(Icons.sync_problem, color: Colors.orange),
            ),
          ],
        ],
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DeliveryDetailPage(delivery: delivery),
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final DeliveryStatus status;
  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case DeliveryStatus.created:
        color = Colors.grey;
        label = DeliveryStatus.created.label;
        break;
      case DeliveryStatus.inProgress:
        color = Colors.orange;
        label = DeliveryStatus.inProgress.label;
        break;
      case DeliveryStatus.completed:
        color = Colors.green;
        label = DeliveryStatus.completed.label;
        break;
    }
    return Chip(label: Text(label), backgroundColor: color.withAlpha(20));
  }
}
