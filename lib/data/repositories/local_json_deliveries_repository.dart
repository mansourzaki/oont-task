import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:oont_home_task/domain/models/delivery.dart';
import 'package:oont_home_task/domain/repositories/deliveris_repository.dart';

class LocalJsonDeliveriesRepository implements DeliverisRepository {
  LocalJsonDeliveriesRepository({
    this.assetPath = 'assets/data/deliveries.json',
  });

  final String assetPath;

  List<Delivery>? _cache;

  Future<List<Delivery>> _load() async {
    if (_cache != null) return _cache!;
    final jsonString = await rootBundle.loadString(assetPath);
    final List<dynamic> list = json.decode(jsonString) as List<dynamic>;
    _cache = list
        .map((e) => Delivery.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cache!;
  }

  @override
  Future<List<Delivery>> getDeliveries() async {
    return await _load();
  }

  @override
  Future<void> updateDeliveryStatus(String id, DeliveryStatus status) async {
    final list = await _load();
    final index = list.indexWhere((deleiveries) => deleiveries.id == id);
    if (index == -1) return;
    list[index] = list[index].copyWith(status: status);
    debugPrint('[Repo] Status updated for $id -> $status');
  }

  @override
  Future<void> updateDeliveryEvent(String id, DeliveryEvent event) async {
    final list = await _load();
    final index = list.indexWhere((deleiveries) => deleiveries.id == id);
    if (index == -1) return;
    final updatedEvents = List<DeliveryEvent>.from(list[index].events)
      ..add(event);
    list[index] = list[index].copyWith(events: updatedEvents);
    debugPrint(
      '[Repo] Event appended for $id: ${event.status} @ ${event.atIso} (${event.latitude}, ${event.longitude})',
    );
  }
}
