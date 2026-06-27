import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/order.dart';
import '../../core/services/order_service.dart';

final _orderDetailProvider =
    FutureProvider.autoDispose.family<AppOrder?, String>(
  (ref, orderId) => OrderService.getOrderById(orderId),
);

// Tracking step definition
class _TrackingStep {
  final String key;
  final String label;
  final String hint;
  final IconData icon;
  const _TrackingStep(this.key, this.label, this.hint, this.icon);
}

const _steps = [
  _TrackingStep('confirmed', 'Order Placed', 'Your order has been received',
      Icons.check_circle_outline),
  _TrackingStep('processing', 'Processing', 'We are packing your items',
      Icons.inventory_2_outlined),
  _TrackingStep('shipped', 'Out for Delivery', 'Your order is on the way',
      Icons.local_shipping_outlined),
  _TrackingStep('delivered', 'Delivered', 'Enjoy your NexaGrow products!',
      Icons.home_outlined),
];

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(_orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order $orderId'),
        actions: [
          orderAsync.value != null
              ? IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => _shareOrder(orderAsync.value!),
                )
              : const SizedBox.shrink(),
        ],
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null)
            return const Center(child: Text('Order not found'));
          return _OrderDetailBody(
              order: order,
              onRefresh: () => ref.refresh(_orderDetailProvider(orderId)));
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _shareOrder(AppOrder order) {
    final text =
        'NexaGrow Order #${order.orderId}\nStatus: ${order.orderStatus.toUpperCase()}\nTotal: ₹${order.totalAmount.toStringAsFixed(0)}';
    Share.share(text);
  }
}

class _OrderDetailBody extends ConsumerStatefulWidget {
  final AppOrder order;
  final VoidCallback onRefresh;
  const _OrderDetailBody({required this.order, required this.onRefresh});

  @override
  ConsumerState<_OrderDetailBody> createState() => _OrderDetailBodyState();
}

class _OrderDetailBodyState extends ConsumerState<_OrderDetailBody> {
  bool _cancelling = false;

  AppOrder get order => widget.order;

  int get _activeStepIndex {
    if (order.orderStatus == 'cancelled') return -1;
    final idx = _steps.indexWhere((s) => s.key == order.orderStatus);
    return idx == -1 ? 0 : idx;
  }

  String _fmt(String? iso) {
    if (iso == null) return '';
    return DateFormat('d MMM yyyy, h:mm a')
        .format(DateTime.parse(iso).toLocal());
  }

  String _fmtDate(String? iso) {
    if (iso == null) return 'TBD';
    return DateFormat('EEE, d MMM yyyy').format(DateTime.parse(iso).toLocal());
  }

  Future<void> _cancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Order?'),
        content: const Text(
            'Are you sure you want to cancel this order? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep Order')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      await OrderService.cancelOrder(order.orderId);
      widget.onRefresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Order cancelled'),
            backgroundColor: AppColors.success));
        context.go('/orders');
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Failed: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  void _cancelOrderImpl() => _cancelOrder();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Tracking Timeline ────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Order Tracking',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      _statusBadge(order.orderStatus),
                    ]),
                const SizedBox(height: 20),
                if (order.orderStatus == 'cancelled')
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      const Icon(Icons.cancel_outlined, color: AppColors.error),
                      const SizedBox(width: 10),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Order Cancelled',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.error)),
                            if (order.cancelledAt != null)
                              Text(_fmt(order.cancelledAt),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textLight)),
                          ]),
                    ]),
                  )
                else
                  _TrackingTimeline(
                      activeIndex: _activeStepIndex, order: order),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Order Info ───────────────────────────────────────────────────
          _card(
            child: Column(children: [
              _infoRow('Order ID', order.orderId, bold: true),
              _infoRow('Order Date', _fmt(order.createdAt)),
              _infoRow(
                  'Payment Method',
                  order.paymentMethod == 'cash_on_delivery'
                      ? 'Cash on Delivery'
                      : 'Razorpay (Online)'),
              _infoRow('Payment Status', order.paymentStatus.toUpperCase()),
              _infoRow(
                  order.deliveredAt != null
                      ? 'Delivered On'
                      : 'Estimated Delivery',
                  order.deliveredAt != null
                      ? _fmtDate(order.deliveredAt)
                      : _fmtDate(order.estimatedDelivery)),
            ]),
          ),
          const SizedBox(height: 14),

          // ── Items ────────────────────────────────────────────────────────
          const Text('Items',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          ...order.items.map((item) => _ItemCard(item: item)),
          const SizedBox(height: 14),

          // ── Order Summary ────────────────────────────────────────────────
          _card(
            child: Column(children: [
              _summaryRow('Subtotal', '₹${order.subtotal.toStringAsFixed(0)}'),
              _summaryRow(
                  'Shipping',
                  order.shippingCost == 0
                      ? 'FREE'
                      : '₹${order.shippingCost.toStringAsFixed(0)}',
                  valueColor:
                      order.shippingCost == 0 ? AppColors.success : null),
              _summaryRow('Tax (GST)', '₹${order.tax.toStringAsFixed(0)}'),
              const Divider(height: 20),
              _summaryRow('Total', '₹${order.totalAmount.toStringAsFixed(0)}',
                  bold: true),
            ]),
          ),
          const SizedBox(height: 14),

          // ── Shipping Address ─────────────────────────────────────────────
          const Text('Shipping Address',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          _card(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.location_on_outlined,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(
                [
                  order.shippingAddress['fullName'],
                  order.shippingAddress['addressLine1'],
                  if (order.shippingAddress['addressLine2'] != null)
                    order.shippingAddress['addressLine2'],
                  '${order.shippingAddress['city']}, ${order.shippingAddress['state']} - ${order.shippingAddress['pincode']}',
                  '+91 ${order.shippingAddress['phone']}',
                ]
                    .where((s) => s != null && (s as String).isNotEmpty)
                    .join('\n'),
                style: const TextStyle(
                    fontSize: 14, height: 1.6, color: AppColors.textPrimary),
              )),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Cancel Button ────────────────────────────────────────────────
          if (order.orderStatus == 'confirmed')
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _cancelling ? null : _cancelOrderImpl,
                icon: _cancelling
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.error))
                    : const Icon(Icons.cancel_outlined),
                label: Text(_cancelling ? 'Cancelling…' : 'Cancel Order'),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Card(
      margin: const EdgeInsets.only(bottom: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(padding: const EdgeInsets.all(16), child: child));

  Widget _infoRow(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
          Flexible(
              child: Text(value,
                  style: TextStyle(
                      fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                      color: AppColors.textPrimary),
                  textAlign: TextAlign.right)),
        ]),
      );

  Widget _summaryRow(String label, String value,
          {bool bold = false, Color? valueColor}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                  fontSize: bold ? 15 : 14,
                  color:
                      bold ? AppColors.textPrimary : AppColors.textSecondary)),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.w500,
                  fontSize: bold ? 16 : 14,
                  color: valueColor ??
                      (bold ? AppColors.primary : AppColors.textPrimary))),
        ]),
      );

  Widget _statusBadge(String status) {
    final Map<String, Color> colors = {
      'confirmed': Colors.blue,
      'processing': Colors.orange,
      'shipped': Colors.purple,
      'delivered': AppColors.success,
      'cancelled': AppColors.error,
    };
    final color = colors[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20)),
      child: Text(status.toUpperCase(),
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _TrackingTimeline extends StatelessWidget {
  final int activeIndex;
  final AppOrder order;
  const _TrackingTimeline({required this.activeIndex, required this.order});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(_steps.length, (i) {
        final step = _steps[i];
        final done = i < activeIndex;
        final active = i == activeIndex;
        final future = i > activeIndex;
        final isLast = i == _steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connector + icon column
            Column(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? AppColors.success
                      : active
                          ? AppColors.primary
                          : AppColors.leaf100,
                  border: Border.all(
                      color: future ? AppColors.leaf200 : Colors.transparent,
                      width: 1.5),
                ),
                child: Icon(done ? Icons.check : step.icon,
                    color: done || active ? Colors.white : AppColors.leaf400,
                    size: 18),
              ),
              if (!isLast)
                Container(
                    width: 2,
                    height: 40,
                    color: done
                        ? AppColors.success.withOpacity(0.4)
                        : AppColors.leaf200),
            ]),
            const SizedBox(width: 14),
            // Text
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 40),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.label,
                          style: TextStyle(
                              fontWeight:
                                  active ? FontWeight.bold : FontWeight.w500,
                              color: future
                                  ? AppColors.textLight
                                  : AppColors.textPrimary,
                              fontSize: 14)),
                      Text(step.hint,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textLight)),
                    ]),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final OrderItem item;
  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final pricing = item.selectedPricing;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: item.productImage != null
                ? CachedNetworkImage(
                    imageUrl: item.productImage!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _img())
                : _img(),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(item.productName,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                if (pricing.isNotEmpty)
                  Text(
                      '${pricing['quantity']}${pricing['unit']} × ${item.quantity}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
              ])),
          Text('₹${item.itemTotal.toStringAsFixed(0)}',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 15)),
        ]),
      ),
    );
  }

  Widget _img() => Container(
      width: 56,
      height: 56,
      color: AppColors.leaf50,
      child: const Icon(Icons.eco_outlined, color: AppColors.leaf300));
}
