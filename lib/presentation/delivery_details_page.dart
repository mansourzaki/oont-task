import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oont_home_task/domain/models/delivery.dart';
import 'package:oont_home_task/presentation/providers.dart';

class DeliveryDetailPage extends ConsumerWidget {
  const DeliveryDetailPage({super.key, required this.delivery});
  final Delivery delivery;
  (num, num) _randomLatLng() {
    final rnd = Random();
    final lat = 51.50 + (rnd.nextDouble() - 0.5) * 0.04;
    final lng = -0.17 + (rnd.nextDouble() - 0.5) * 0.04;
    return (
      double.parse(lat.toStringAsFixed(3)),
      double.parse(lng.toStringAsFixed(3)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveDeliveryAsync = ref.watch(deliveryByIdProvider(delivery.id));
    final liveDelivery = liveDeliveryAsync.maybeWhen(
      data: (d) => d ?? delivery,
      orElse: () => delivery,
    );
    Delivery optimistic = liveDelivery;
    final pending = ref
        .watch(pendingEventsProvider)
        .where((p) => p.deliveryId == delivery.id)
        .toList(growable: false);
    final hasPendingStart = pending.any(
      (p) => p.label.toLowerCase().contains('started'),
    );
    final hasPendingComplete = pending.any(
      (p) => p.label.toLowerCase().contains('completed'),
    );
    final DeliveryStatus effectiveStatus = hasPendingComplete
        ? DeliveryStatus.completed
        : hasPendingStart
        ? DeliveryStatus.inProgress
        : liveDelivery.status;
    return Scaffold(
      appBar: AppBar(title: Text('Delivery Details ${delivery.id}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              liveDelivery.customerName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(liveDelivery.address),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ActionButton(
                  label: 'Start Delivery',
                  color: Colors.orange,
                  enabled: effectiveStatus == DeliveryStatus.created,
                  onPressed: () async {
                    try {
                      final isOffline = ref.read(offlineModeProvider);
                      final nowIso = DateTime.now().toUtc().toIso8601String();
                      final coords = _randomLatLng();
                      if (effectiveStatus != DeliveryStatus.created) {
                        return;
                      }
                      if (isOffline) {
                        optimistic = Delivery(
                          id: optimistic.id,
                          customerName: optimistic.customerName,
                          address: optimistic.address,
                          status: DeliveryStatus.inProgress,
                          events: [
                            ...optimistic.events,
                            DeliveryEvent(
                              status: DeliveryStatus.inProgress.label,
                              atIso: nowIso,
                              latitude: coords.$1,
                              longitude: coords.$2,
                            ),
                          ],
                        );
                        ref
                            .read(pendingEventsProvider.notifier)
                            .add(
                              delivery.id,
                              DeliveryEvent(
                                status:
                                    'Delivery started (trying to reconnect)',
                                atIso: nowIso,
                                latitude: coords.$1,
                                longitude: coords.$2,
                              ),
                              'Delivery started (trying to reconnect)',
                            );
                        ref.read(queueProvider.notifier).enqueue((repo) async {
                          await repo.updateDeliveryStatus(
                            delivery.id,
                            DeliveryStatus.inProgress,
                          );
                          await repo.updateDeliveryEvent(
                            delivery.id,
                            DeliveryEvent(
                              status: DeliveryStatus.inProgress.label,
                              atIso: nowIso,
                              latitude: coords.$1,
                              longitude: coords.$2,
                            ),
                          );
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Queued: Start Delivery'),
                          ),
                        );
                      } else {
                        await ref
                            .read(deliveriesRepositoryProvider)
                            .updateDeliveryStatus(
                              delivery.id,
                              DeliveryStatus.inProgress,
                            );
                        await ref
                            .read(deliveriesRepositoryProvider)
                            .updateDeliveryEvent(
                              delivery.id,
                            DeliveryEvent(
                              status: DeliveryStatus.inProgress.label,
                                atIso: nowIso,
                                latitude: coords.$1,
                                longitude: coords.$2,
                              ),
                            );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Started')),
                          );
                        }
                        ref.invalidate(deliveriesProvider);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('$e')));
                      }
                    }
                  },
                ),
                _ActionButton(
                  label: 'Complete Delivery',
                  color: Colors.green,
                  enabled: effectiveStatus == DeliveryStatus.inProgress,
                  onPressed: () async {
                    try {
                      final isOffline = ref.read(offlineModeProvider);
                      final nowIso = DateTime.now().toUtc().toIso8601String();
                      final coords = _randomLatLng();
                      if (effectiveStatus != DeliveryStatus.inProgress) {
                        return;
                      }
                      if (isOffline) {
                        optimistic = Delivery(
                          id: optimistic.id,
                          customerName: optimistic.customerName,
                          address: optimistic.address,
                          status: DeliveryStatus.completed,
                          events: [
                            ...optimistic.events,
                            DeliveryEvent(
                              status: DeliveryStatus.completed.label,
                              atIso: nowIso,
                              latitude: coords.$1,
                              longitude: coords.$2,
                            ),
                          ],
                        );
                        ref
                            .read(pendingEventsProvider.notifier)
                            .add(
                              delivery.id,
                              DeliveryEvent(
                                status:
                                    'Delivery completed (trying to reconnect)',
                                atIso: nowIso,
                                latitude: coords.$1,
                                longitude: coords.$2,
                              ),
                              'Delivery completed (trying to reconnect)',
                            );
                        ref.read(queueProvider.notifier).enqueue((repo) async {
                          await repo.updateDeliveryStatus(
                            delivery.id,
                            DeliveryStatus.completed,
                          );
                          await repo.updateDeliveryEvent(
                            delivery.id,
                            DeliveryEvent(
                              status: DeliveryStatus.completed.label,
                              atIso: nowIso,
                              latitude: coords.$1,
                              longitude: coords.$2,
                            ),
                          );
                        });
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Queued: Complete Delivery'),
                            ),
                          );
                        }
                      } else {
                        await ref
                            .read(deliveriesRepositoryProvider)
                            .updateDeliveryStatus(
                              delivery.id,
                              DeliveryStatus.completed,
                            );
                        await ref
                            .read(deliveriesRepositoryProvider)
                            .updateDeliveryEvent(
                              delivery.id,
                            DeliveryEvent(
                              status: DeliveryStatus.completed.label,
                                atIso: nowIso,
                                latitude: coords.$1,
                                longitude: coords.$2,
                              ),
                            );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Completed')),
                          );
                        }
                        ref.invalidate(deliveriesProvider);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('$e')));
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Events', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  ...liveDelivery.events.map(
                    (ev) => ListTile(
                      leading: Icon(
                        ev.status == DeliveryStatus.completed.label
                            ? Icons.flag
                            : Icons.play_arrow,
                      ),
                      title: Text(ev.status),
                      subtitle: Text(
                        '${ev.atIso} • (${ev.latitude.toStringAsFixed(4)}, ${ev.longitude.toStringAsFixed(4)})',
                      ),
                    ),
                  ),
                  ...pending.map(
                    (p) => ListTile(
                      leading: const Icon(
                        Icons.sync_problem,
                        color: Colors.orange,
                      ),
                      title: Text(p.label),
                      subtitle: Text(
                        '${p.event.atIso} • (${p.event.latitude.toStringAsFixed(4)}, ${p.event.longitude.toStringAsFixed(4)})',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onPressed,
    required this.enabled,
    required this.color,
  });
  final String label;
  final VoidCallback onPressed;
  final bool enabled;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 56,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
