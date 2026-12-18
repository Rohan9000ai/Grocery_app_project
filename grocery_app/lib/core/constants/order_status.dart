import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

// The one list of order statuses, used by the customer timeline
// and the admin "Change Status" dropdown.
enum OrderStatus {
  placed('placed', 'Placed'),
  confirmed('confirmed', 'Confirmed'),
  packed('packed', 'Packed'),
  outForDelivery('out_for_delivery', 'Out for delivery'),
  delivered('delivered', 'Delivered'),
  cancelled('cancelled', 'Cancelled');

  // value = the text saved in Firestore, label = the text the user sees.
  final String value;
  final String label;
  const OrderStatus(this.value, this.label);

  // Turns the Firestore text back into an enum.
  static OrderStatus fromValue(String? value) {
    return OrderStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => OrderStatus.placed,
    );
  }

  // A customer can cancel only before the order is packed.
  bool get canCancel => this == placed || this == confirmed;

  // "Ongoing" filter on the My Orders screen.
  bool get isOngoing => this != delivered && this != cancelled;

  // Chip color for each status.
  Color get color {
    switch (this) {
      case OrderStatus.placed:
        return AppColors.warning;
      case OrderStatus.confirmed:
      case OrderStatus.packed:
      case OrderStatus.outForDelivery:
        return AppColors.accent;
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.cancelled:
        return AppColors.error;
    }
  }
}