import 'package:oont_home_task/domain/models/delivery.dart';

abstract class DeliverisRepository {
  Future<List<Delivery>> getDeliveries();

  Future<void> updateDeliveryStatus(String id, DeliveryStatus status);
  Future<void> updateDeliveryEvent(String id, DeliveryEvent event);
}
