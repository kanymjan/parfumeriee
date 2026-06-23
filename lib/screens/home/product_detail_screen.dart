import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/product.dart';
import '../../models/order.dart';
import '../../providers/cart_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/sound_service.dart';
import '../../theme/app_theme.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _selectedSize = '';

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
  }

  void _showBuyNow() {
    SoundService().playTap();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BuyNowSheet(
        product: widget.product,
        selectedSize: _selectedSize,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final p = widget.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: AppColors.gold),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: p.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: AppColors.surface),
                    errorWidget: (_, _, _) => Container(
                      color: AppColors.surface,
                      child: const Icon(Icons.spa, color: AppColors.gold, size: 80),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.9),
                        ],
                        stops: const [0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.brand.toUpperCase(),
                    style: GoogleFonts.lato(
                      color: AppColors.gold,
                      fontSize: 12,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    p.name,
                    style: GoogleFonts.playfairDisplay(
                      color: AppColors.textPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Категория бейдж
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      p.category,
                      style: GoogleFonts.lato(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (i) => Icon(
                          i < p.rating.floor() ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: AppColors.gold,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${p.rating}  (${p.reviewCount} отзывов)',
                        style: GoogleFonts.lato(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    p.description,
                    style: GoogleFonts.lato(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Выберите объём',
                    style: GoogleFonts.playfairDisplay(
                      color: AppColors.gold,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: p.sizes.map((size) {
                      final sel = _selectedSize == size;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedSize = size),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.gold : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: sel ? AppColors.gold : AppColors.primary,
                            ),
                          ),
                          child: Text(
                            size,
                            style: GoogleFonts.lato(
                              color: sel ? AppColors.background : AppColors.textSecondary,
                              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  // Цена + доставка
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Цена',
                                style: GoogleFonts.lato(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '\$${p.price.toStringAsFixed(0)}',
                                style: GoogleFonts.playfairDisplay(
                                  color: AppColors.gold,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.local_shipping_outlined,
                                    size: 14, color: Colors.green),
                                const SizedBox(width: 4),
                                Text(
                                  'Бесплатная доставка',
                                  style: GoogleFonts.lato(
                                    color: Colors.green,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Доставка 3–7 дней',
                              style: GoogleFonts.lato(
                                color: AppColors.textLight,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Главная кнопка
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.flash_on_rounded),
                      label: Text(
                        'Купить сейчас — \$${p.price.toStringAsFixed(0)}',
                        style: GoogleFonts.lato(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _showBuyNow,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                      label: const Text('В корзину'),
                      onPressed: () {
                        SoundService().playCartAdd();
                        cart.addItem(p, size: _selectedSize);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${p.name} добавлен в корзину',
                              style: GoogleFonts.lato(),
                            ),
                            backgroundColor: AppColors.card,
                            duration: const Duration(seconds: 2),
                            action: SnackBarAction(
                              label: 'Открыть',
                              textColor: AppColors.gold,
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ──── Bottom sheet быстрой покупки ────
class _BuyNowSheet extends StatefulWidget {
  final Product product;
  final String selectedSize;
  const _BuyNowSheet({required this.product, required this.selectedSize});

  @override
  State<_BuyNowSheet> createState() => _BuyNowSheetState();
}

class _BuyNowSheetState extends State<_BuyNowSheet> {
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

  Future<void> _placeOrder() async {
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
      final estimatedDelivery = DateTime.now().add(
        Duration(days: 3 + (widget.product.price > 100 ? 2 : 4)),
      );
      final order = AppOrder(
        id: '',
        userId: user?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}',
        customerName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        items: [
          OrderItem(
            productId: widget.product.id,
            productName: widget.product.name,
            productImage: widget.product.imageUrl,
            quantity: 1,
            price: widget.product.price,
            size: widget.selectedSize,
          ),
        ],
        total: widget.product.price,
        status: 'Обрабатывается',
        address: _addressCtrl.text.trim(),
        createdAt: DateTime.now(),
        estimatedDelivery: estimatedDelivery,
      );
      await FirestoreService().createOrder(order);

      if (!mounted) return;
      Navigator.pop(context);
      SoundService().playOrderSuccess();
      _showConfirmation(estimatedDelivery);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showConfirmation(DateTime delivery) {
    showDialog(
      context: context,
      builder: (_) => _OrderConfirmDialog(
        productName: widget.product.name,
        size: widget.selectedSize,
        price: widget.product.price,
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
                  color: AppColors.textSecondary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Товар
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: widget.product.imageUrl,
                    width: 60, height: 60, fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      width: 60, height: 60, color: AppColors.card,
                      child: const Icon(Icons.spa, color: AppColors.gold),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.product.brand,
                          style: GoogleFonts.lato(color: AppColors.gold, fontSize: 11, letterSpacing: 1.5)),
                      Text(widget.product.name,
                          style: GoogleFonts.playfairDisplay(
                              color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
                      Text('${widget.selectedSize}  •  \$${widget.product.price.toStringAsFixed(0)}',
                          style: GoogleFonts.lato(color: AppColors.gold, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Данные покупателя (гость)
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
                  labelText: 'Телефон',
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
                hintText: 'Улица, дом, квартира',
              ),
            ),
            const SizedBox(height: 16),
            // Способ оплаты
            Text('Оплата', style: GoogleFonts.lato(
                color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                _PaymentChip(
                  label: 'Картой',
                  icon: Icons.credit_card,
                  selected: _paymentMethod == 'card',
                  onTap: () => setState(() => _paymentMethod = 'card'),
                ),
                const SizedBox(width: 10),
                _PaymentChip(
                  label: 'Наличными',
                  icon: Icons.payments_outlined,
                  selected: _paymentMethod == 'cash',
                  onTap: () => setState(() => _paymentMethod = 'cash'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Доставка информация
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, color: Colors.green, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Бесплатная доставка · 3–7 рабочих дней',
                      style: GoogleFonts.lato(color: Colors.green.shade700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 22, width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.background),
                      )
                    : Text(
                        'Заказать · \$${widget.product.price.toStringAsFixed(0)}',
                        style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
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
                    'Есть аккаунт? Войти',
                    style: GoogleFonts.lato(color: AppColors.textSecondary, fontSize: 13),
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

class _PaymentChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _PaymentChip({
    required this.label, required this.icon,
    required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.12) : AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16,
                color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.lato(
              color: selected ? AppColors.primary : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            )),
          ],
        ),
      ),
    );
  }
}

class _OrderConfirmDialog extends StatelessWidget {
  final String productName;
  final String size;
  final double price;
  final String address;
  final DateTime estimatedDelivery;

  const _OrderConfirmDialog({
    required this.productName,
    required this.size,
    required this.price,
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
          // Иконка успеха
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: Colors.green, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            'Заказ оформлен!',
            style: GoogleFonts.playfairDisplay(
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$productName ($size)',
            style: GoogleFonts.lato(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          // Трекинг доставки
          _DeliveryStep(
            icon: Icons.inventory_2_outlined,
            title: 'Принят в обработку',
            subtitle: 'Сейчас',
            done: true,
          ),
          _DeliveryStep(
            icon: Icons.local_shipping_outlined,
            title: 'Передан в доставку',
            subtitle: '1–2 дня',
            done: false,
          ),
          _DeliveryStep(
            icon: Icons.home_outlined,
            title: 'Доставка по адресу',
            subtitle: _formatDate(estimatedDelivery),
            done: false,
            isLast: true,
          ),
          const SizedBox(height: 16),
          // Адрес
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    address,
                    style: GoogleFonts.lato(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
              ],
            ),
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

class _DeliveryStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final bool isLast;

  const _DeliveryStep({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = done ? Colors.green : AppColors.textLight;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: done
                    ? Colors.green.withValues(alpha: 0.15)
                    : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? Colors.green : AppColors.divider,
                ),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            if (!isLast)
              Container(
                width: 1, height: 24,
                color: done ? Colors.green.withValues(alpha: 0.3) : AppColors.divider,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: GoogleFonts.lato(
                    color: done ? AppColors.textPrimary : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: done ? FontWeight.w600 : FontWeight.normal,
                  )),
              Text(subtitle,
                  style: GoogleFonts.lato(
                    color: AppColors.textLight, fontSize: 11,
                  )),
            ],
          ),
        ),
      ],
    );
  }
}
