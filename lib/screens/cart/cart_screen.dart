import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/cart_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/sound_service.dart';
import '../../models/order.dart';
import '../../theme/app_theme.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Корзина',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () => cart.clear(),
              child: Text(
                'Очистить',
                style: GoogleFonts.lato(color: AppColors.error),
              ),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 80,
                    color: AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Корзина пуста',
                    style: GoogleFonts.playfairDisplay(
                      color: AppColors.textSecondary,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Добавьте парфюм из каталога',
                    style: GoogleFonts.lato(color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    itemCount: cart.items.length,
                    itemBuilder: (_, i) {
                      final item = cart.items[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: item.product.imageUrl,
                                width: 68, height: 68, fit: BoxFit.cover,
                                errorWidget: (_, _, _) => Container(
                                  width: 68, height: 68, color: AppColors.surface,
                                  child: const Icon(Icons.spa, color: AppColors.gold),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.brand,
                                    style: GoogleFonts.lato(
                                      color: AppColors.gold,
                                      fontSize: 10,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  Text(
                                    item.product.name,
                                    style: GoogleFonts.playfairDisplay(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.selectedSize}  ·  \$${item.product.price.toStringAsFixed(0)} × ${item.quantity}',
                                    style: GoogleFonts.lato(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '\$${item.total.toStringAsFixed(0)}',
                                    style: GoogleFonts.lato(
                                      color: AppColors.gold,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Счётчик
                            Column(
                              children: [
                                _CountBtn(
                                  icon: Icons.add,
                                  onTap: () => cart.increment(
                                    item.product.id, item.selectedSize),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Text(
                                    '${item.quantity}',
                                    style: GoogleFonts.lato(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                _CountBtn(
                                  icon: Icons.remove,
                                  onTap: () => cart.decrement(
                                    item.product.id, item.selectedSize),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                _CheckoutBar(cart: cart),
              ],
            ),
    );
  }
}

class _CountBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CountBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primary),
        ),
        child: Icon(icon, size: 16, color: AppColors.gold),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final CartProvider cart;
  const _CheckoutBar({required this.cart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Итого (${cart.itemCount} позиц.):',
                style: GoogleFonts.lato(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              Text(
                '\$${cart.total.toStringAsFixed(0)}',
                style: GoogleFonts.playfairDisplay(
                  color: AppColors.gold,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined,
                  size: 14, color: Colors.green),
              const SizedBox(width: 4),
              Text(
                'Бесплатная доставка · 3–7 дней',
                style: GoogleFonts.lato(color: Colors.green, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.flash_on_rounded),
              label: const Text('Оформить заказ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: GoogleFonts.lato(
                  fontSize: 16, fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                SoundService().playTap();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => _CartCheckoutSheet(cart: cart),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CartCheckoutSheet extends StatefulWidget {
  final CartProvider cart;
  const _CartCheckoutSheet({required this.cart});

  @override
  State<_CartCheckoutSheet> createState() => _CartCheckoutSheetState();
}

class _CartCheckoutSheetState extends State<_CartCheckoutSheet> {
  final _addressCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _paymentMethod = 'card';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null) _nameCtrl.text = user!.displayName!;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите адрес доставки'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      final estimatedDelivery = DateTime.now().add(const Duration(days: 5));
      final order = AppOrder(
        id: '',
        userId: user?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}',
        customerName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        items: widget.cart.items
            .map((i) => OrderItem(
                  productId: i.product.id,
                  productName: i.product.name,
                  productImage: i.product.imageUrl,
                  quantity: i.quantity,
                  price: i.product.price,
                  size: i.selectedSize,
                ))
            .toList(),
        total: widget.cart.total,
        status: 'Обрабатывается',
        address: _addressCtrl.text.trim(),
        createdAt: DateTime.now(),
        estimatedDelivery: estimatedDelivery,
      );
      await FirestoreService().createOrder(order);
      widget.cart.clear();
      if (!mounted) return;
      Navigator.pop(context);
      SoundService().playOrderSuccess();
      _showSuccess(estimatedDelivery);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccess(DateTime delivery) {
    showDialog(
      context: context,
      builder: (_) => _CartConfirmDialog(
        itemCount: widget.cart.items.length,
        total: widget.cart.total,
        address: _addressCtrl.text.trim(),
        estimatedDelivery: delivery,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Оформление заказа',
              style: GoogleFonts.playfairDisplay(
                color: AppColors.gold,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.cart.itemCount} товар · \$${widget.cart.total.toStringAsFixed(0)}',
              style: GoogleFonts.lato(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            if (user == null) ...[
              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Ваше имя',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Телефон для связи',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _addressCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Адрес доставки *',
                prefixIcon: Icon(Icons.location_on_outlined),
                hintText: 'Улица, дом, квартира, город',
              ),
            ),
            const SizedBox(height: 16),
            Text('Способ оплаты',
                style: GoogleFonts.lato(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                _PayChip(
                  label: 'Банковская карта',
                  icon: Icons.credit_card,
                  selected: _paymentMethod == 'card',
                  onTap: () => setState(() => _paymentMethod = 'card'),
                ),
                const SizedBox(width: 10),
                _PayChip(
                  label: 'Наличные',
                  icon: Icons.payments_outlined,
                  selected: _paymentMethod == 'cash',
                  onTap: () => setState(() => _paymentMethod = 'cash'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _SummaryRow('Товары (${widget.cart.itemCount} шт.)',
                      '\$${widget.cart.total.toStringAsFixed(0)}'),
                  const SizedBox(height: 6),
                  _SummaryRow('Доставка', 'Бесплатно', green: true),
                  const Divider(height: 16, color: AppColors.divider),
                  _SummaryRow('Итого', '\$${widget.cart.total.toStringAsFixed(0)}',
                      bold: true),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _loading ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 22, width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.background))
                    : Text(
                        'Подтвердить · \$${widget.cart.total.toStringAsFixed(0)}',
                        style: GoogleFonts.lato(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            if (user == null) ...[
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/login');
                  },
                  child: Text(
                    'Войти для быстрого заказа',
                    style: GoogleFonts.lato(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PayChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _PayChip({
    required this.label, required this.icon,
    required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15,
                color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.lato(
              color: selected ? AppColors.primary : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            )),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final bool green;
  const _SummaryRow(this.label, this.value,
      {this.bold = false, this.green = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.lato(
              color: AppColors.textSecondary,
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            )),
        Text(value,
            style: GoogleFonts.lato(
              color: green
                  ? Colors.green
                  : (bold ? AppColors.gold : AppColors.textPrimary),
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            )),
      ],
    );
  }
}

class _CartConfirmDialog extends StatelessWidget {
  final int itemCount;
  final double total;
  final String address;
  final DateTime estimatedDelivery;
  const _CartConfirmDialog({
    required this.itemCount,
    required this.total,
    required this.address,
    required this.estimatedDelivery,
  });

  String _formatDate(DateTime d) {
    const months = [
      '', 'янв', 'фев', 'мар', 'апр', 'май', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'
    ];
    return '${d.day} ${months[d.month]}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: Colors.green, size: 36),
          ),
          const SizedBox(height: 16),
          Text('Заказ принят!',
              style: GoogleFonts.playfairDisplay(
                color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('$itemCount товар на \$${total.toStringAsFixed(0)}',
              style: GoogleFonts.lato(color: AppColors.textSecondary, fontSize: 14)),
          const SizedBox(height: 20),
          // Прогресс доставки
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _StatusRow(Icons.inventory_2_outlined, 'Заказ обрабатывается', 'Сейчас', true),
                const SizedBox(height: 12),
                _StatusRow(Icons.local_shipping_outlined, 'В пути', '1–3 дня', false),
                const SizedBox(height: 12),
                _StatusRow(Icons.home_outlined, 'Доставлено',
                    _formatDate(estimatedDelivery), false),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (address.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(address,
                      style: GoogleFonts.lato(
                          color: AppColors.textSecondary, fontSize: 12),
                      maxLines: 2),
                ),
              ],
            ),
          const SizedBox(height: 16),
        ],
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Отлично!',
                style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String time;
  final bool active;
  const _StatusRow(this.icon, this.title, this.time, this.active);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon,
            size: 18,
            color: active ? Colors.green : AppColors.textLight),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title,
              style: GoogleFonts.lato(
                color: active ? AppColors.textPrimary : AppColors.textLight,
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              )),
        ),
        Text(time,
            style: GoogleFonts.lato(
              color: active ? Colors.green : AppColors.textLight,
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            )),
      ],
    );
  }
}
