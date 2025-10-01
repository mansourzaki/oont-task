import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oont_home_task/data/repositories/local_json_deliveries_repository.dart';
import 'package:oont_home_task/domain/models/delivery.dart';
import 'package:oont_home_task/domain/repositories/deliveris_repository.dart';

final Provider<DeliverisRepository> deliveriesRepositoryProvider =
    Provider((ref) => LocalJsonDeliveriesRepository());

final FutureProvider<List<Delivery>> deliveriesProvider = FutureProvider(
  (ref) => ref.read(deliveriesRepositoryProvider).getDeliveries(),
);

final deliveryByIdProvider = FutureProvider.family<Delivery?, String>((ref, id) async {
  final list = await ref.watch(deliveriesProvider.future);
  for (final d in list) {
    if (d.id == id) return d;
  }
  return null;
});

class OfflineMode extends Notifier<bool> {
  @override
  bool build() => true;
  void set(bool value) => state = value;
}

final offlineModeProvider = NotifierProvider<OfflineMode, bool>(
  OfflineMode.new,
);

typedef QueuedAction = Future<void> Function(DeliverisRepository repository);

class QueueController extends Notifier<List<QueuedAction>> {
  @override
  List<QueuedAction> build() => const [];

  void enqueue(QueuedAction action) {
    state = [...state, action];
  }

  Future<void> replay() async {
    final repo = ref.read(deliveriesRepositoryProvider);
    debugPrint('[Queue] Replaying ${state.length} queued actions...');
    var i = 0;
    for (final action in state) {
      i++;
      debugPrint('[Queue] Applying action #$i');
      await action(repo);
    }
    debugPrint('[Queue] Replay complete.');
    state = const [];
  }
}

final queueProvider = NotifierProvider<QueueController, List<QueuedAction>>(
  QueueController.new,
);

// Pending events to display while offline
class PendingViewEvent {
  PendingViewEvent({required this.deliveryId, required this.event, required this.label});
  final String deliveryId;
  final DeliveryEvent event;
  final String label;
}

class PendingEventsController extends Notifier<List<PendingViewEvent>> {
  @override
  List<PendingViewEvent> build() => const [];

  void add(String deliveryId, DeliveryEvent event, String label) {
    state = [...state, PendingViewEvent(deliveryId: deliveryId, event: event, label: label)];
  }

  void clearAll() {
    state = const [];
  }
}

final pendingEventsProvider = NotifierProvider<PendingEventsController, List<PendingViewEvent>>(
  PendingEventsController.new,
);

