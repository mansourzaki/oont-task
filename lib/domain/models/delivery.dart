import 'package:json_annotation/json_annotation.dart';

part 'delivery.g.dart';

@JsonSerializable()
class Delivery {
  final String id;
  @JsonKey(name: 'customer')
  final String customerName;
  final String address;
  @JsonKey(unknownEnumValue: DeliveryStatus.created)
  final DeliveryStatus status;
  final List<DeliveryEvent> events;

  Delivery({
    required this.id,
    required this.customerName,
    required this.address,
    required this.status,
    this.events = const [],
  });

  factory Delivery.fromJson(Map<String, dynamic> json) =>
      _$DeliveryFromJson(json);
  Map<String, dynamic> toJson() => _$DeliveryToJson(this);

  Delivery copyWith({
    String? id,
    String? customerName,
    String? address,
    DeliveryStatus? status,
    List<DeliveryEvent>? events,
  }) {
    return Delivery(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      address: address ?? this.address,
      status: status ?? this.status,
      events: events ?? this.events,
    );
  }
}

@JsonSerializable()
class DeliveryEvent {
  final String status;
  @JsonKey(name: 'at')
  final String atIso;
  @JsonKey(name: 'lat')
  final num latitude;
  @JsonKey(name: 'lng')
  final num longitude;

  DeliveryEvent({
    required this.status,
    required this.atIso,
    required this.latitude,
    required this.longitude,
  });

  factory DeliveryEvent.fromJson(Map<String, dynamic> json) =>
      _$DeliveryEventFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryEventToJson(this);
}

enum DeliveryStatus {
  @JsonValue('Created')
  created,
  @JsonValue('In Progress')
  inProgress,
  @JsonValue('Completed')
  completed;

  String get label => switch (this) {
    DeliveryStatus.created => 'New',
    DeliveryStatus.inProgress => 'In Progress',
    DeliveryStatus.completed => 'Completed',
  };
}
