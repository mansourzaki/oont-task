// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Delivery _$DeliveryFromJson(Map<String, dynamic> json) => Delivery(
  id: json['id'] as String,
  customerName: json['customer'] as String,
  address: json['address'] as String,
  status: $enumDecode(
    _$DeliveryStatusEnumMap,
    json['status'],
    unknownValue: DeliveryStatus.created,
  ),
  events:
      (json['events'] as List<dynamic>?)
          ?.map((e) => DeliveryEvent.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$DeliveryToJson(Delivery instance) => <String, dynamic>{
  'id': instance.id,
  'customer': instance.customerName,
  'address': instance.address,
  'status': _$DeliveryStatusEnumMap[instance.status]!,
  'events': instance.events,
};

const _$DeliveryStatusEnumMap = {
  DeliveryStatus.created: 'Created',
  DeliveryStatus.inProgress: 'In Progress',
  DeliveryStatus.completed: 'Completed',
};

DeliveryEvent _$DeliveryEventFromJson(Map<String, dynamic> json) =>
    DeliveryEvent(
      status: json['status'] as String,
      atIso: json['at'] as String,
      latitude: json['lat'] as num,
      longitude: json['lng'] as num,
    );

Map<String, dynamic> _$DeliveryEventToJson(DeliveryEvent instance) =>
    <String, dynamic>{
      'status': instance.status,
      'at': instance.atIso,
      'lat': instance.latitude,
      'lng': instance.longitude,
    };
