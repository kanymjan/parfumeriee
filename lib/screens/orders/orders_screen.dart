import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../models/order.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_theme.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              'Мои заказы',
              style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
            ),
          ),
          body: user == null
              ? const _EmptyOrders()
              : StreamBuilder<List<AppOrder>>(
                  stream: FirestoreService().getUserOrders(user.uid),
                  builder: (context, snap) {
                    final orders = snap.data ?? [];

                    if (snap.connectionState == ConnectionState.waiting &&
                        orders.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.gold),
                      );
                    }
                    if (orders.isEmpty) {
                      return const _EmptyOrders();
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (_, i) => _OrderCard(order: orders[i]),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: AppColors.textSecondary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Заказов пока нет',
            style: GoogleFonts.playfairDisplay(
              color: AppColors.textSecondary,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ваши заказы появятся здесь',
            style: GoogleFonts.lato(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final AppOrder order;
  const _OrderCard({required this.order});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleStatusCheck();
  }

  void _scheduleStatusCheck() {
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _maybeAdvanceStatus();
    });
    // also run immediately on first build
    Future.microtask(_maybeAdvanceStatus);
  }

  void _maybeAdvanceStatus() {
    final elapsed = DateTime.now().difference(widget.order.createdAt);
    final status = widget.order.status;
    if (elapsed.inMinutes >= 4 && status == 'В пути') {
      FirestoreService().updateOrderStatus(widget.order.id, 'Доставлен');
    } else if (elapsed.inMinutes >= 1 && status == 'Обрабатывается') {
      FirestoreService().updateOrderStatus(widget.order.id, 'В пути');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Доставлен':
        return Colors.green;
      case 'В пути':
        return Colors.blue;
      case 'Отменён':
        return AppColors.error;
      default:
        return AppColors.gold;
    }
  }

  int _statusStep(String status) {
    switch (status) {
      case 'Доставлен':
        return 3;
      case 'В пути':
        return 2;
      case 'Обрабатывается':
        return 1;
      default:
        return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final step = _statusStep(order.status);
    final statusColor = _statusColor(order.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Шапка заказа
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Заказ #${order.id.length >= 8 ? order.id.substring(0, 8).toUpperCase() : order.id.toUpperCase()}',
                      style: GoogleFonts.lato(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      DateFormat('dd.MM.yyyy  HH:mm').format(order.createdAt),
                      style: GoogleFonts.lato(
                        color: AppColors.textLight,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: GoogleFonts.lato(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Товары
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.spa, color: AppColors.gold, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${item.productName} · ${item.size}',
                    style: GoogleFonts.lato(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (item.quantity > 1)
                  Text('×${item.quantity}',
                      style: GoogleFonts.lato(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      )),
              ],
            ),
          )),

          const Divider(height: 1, color: AppColors.divider),

          // Трекер доставки
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _TrackDot(done: step >= 1, active: step == 1),
                    _TrackLine(done: step >= 2),
                    _TrackDot(done: step >= 2, active: step == 2),
                    _TrackLine(done: step >= 3),
                    _TrackDot(done: step >= 3, active: step == 3),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _TrackLabel('Принят', step >= 1),
                    _TrackLabel('В пути', step >= 2),
                    _TrackLabel('Доставлен', step >= 3),
                  ],
                ),
              ],
            ),
          ),

          // Ожидаемая дата доставки
          if (order.estimatedDelivery != null && order.status != 'Доставлен')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      size: 13, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Ожидаемая доставка: ${DateFormat('dd MMMM', 'ru').format(order.estimatedDelivery!)}',
                    style: GoogleFonts.lato(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // Адрес и сумма
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (order.address.isNotEmpty)
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: AppColors.textLight),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            order.address,
                            style: GoogleFonts.lato(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  '\$${order.total.toStringAsFixed(0)}',
                  style: GoogleFonts.playfairDisplay(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackDot extends StatelessWidget {
  final bool done;
  final bool active;
  const _TrackDot({required this.done, required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20, height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.primary : Colors.white,
        border: Border.all(
          color: done ? AppColors.primary : AppColors.divider,
          width: 2,
        ),
      ),
      child: done
          ? const Icon(Icons.check, size: 12, color: Colors.white)
          : null,
    );
  }
}

class _TrackLine extends StatelessWidget {
  final bool done;
  const _TrackLine({required this.done});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        color: done ? AppColors.primary : AppColors.divider,
      ),
    );
  }
}

class _TrackLabel extends StatelessWidget {
  final String label;
  final bool done;
  const _TrackLabel(this.label, this.done);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      child: Text(
        label,
        style: GoogleFonts.lato(
          color: done ? AppColors.primary : AppColors.textLight,
          fontSize: 10,
          fontWeight: done ? FontWeight.w600 : FontWeight.normal,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
