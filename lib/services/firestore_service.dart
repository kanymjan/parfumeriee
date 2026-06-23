import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/order.dart';

final List<Product> localProducts = [
  // ─── ЖЕНСКИЕ ───────────────────────────────────────────────────────
  Product(
    id: 'local_1',
    name: 'Chanel No. 5',
    brand: 'Chanel',
    description: 'Легендарный цветочный аромат. Нотки жасмина, розы и иланг-иланга создают неповторимый шлейф роскоши. Создан Эрнестом Бо в 1921 году.',
    price: 135,
    imageUrl: 'https://images.unsplash.com/photo-1541643600914-78b084683702?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.9,
    reviewCount: 3241,
    sizes: ['30 мл', '50 мл', '100 мл'],
  ),
  Product(
    id: 'local_2',
    name: 'Black Opium',
    brand: 'Yves Saint Laurent',
    description: 'Соблазнительный кофейно-цветочный аромат. Взрыв кофе, белого чая и жасмина. Дерзкий, чувственный, захватывающий.',
    price: 98,
    imageUrl: 'https://images.unsplash.com/photo-1587017539504-67cfbddac569?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.7,
    reviewCount: 2156,
    sizes: ['30 мл', '50 мл', '90 мл'],
  ),
  Product(
    id: 'local_3',
    name: 'La Vie Est Belle',
    brand: 'Lancôme',
    description: 'Жизнь прекрасна — и этот аромат напоминает вам об этом каждый день. Нотки ириса, пралине и сандала.',
    price: 85,
    imageUrl: 'https://images.unsplash.com/photo-1615634260167-c8cdede054de?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.6,
    reviewCount: 1812,
    sizes: ['30 мл', '50 мл', '75 мл'],
  ),
  Product(
    id: 'local_4',
    name: 'Coco Mademoiselle',
    brand: 'Chanel',
    description: 'Элегантный восточно-цветочный аромат с нотками апельсина, розы и пачули. Для независимой женщины.',
    price: 145,
    imageUrl: 'https://images.unsplash.com/photo-1563170351-be82bc888aa4?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.9,
    reviewCount: 2889,
    sizes: ['35 мл', '50 мл', '100 мл'],
  ),
  Product(
    id: 'local_5',
    name: 'Miss Dior',
    brand: 'Dior',
    description: 'Романтичный букет пиона, розы и мандарина. Свежесть утренней розы, нежность женственности.',
    price: 92,
    imageUrl: 'https://images.unsplash.com/photo-1592945403244-b3fbafd7f539?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.8,
    reviewCount: 1654,
    sizes: ['30 мл', '50 мл', '100 мл'],
  ),
  Product(
    id: 'local_6',
    name: "J'adore",
    brand: 'Dior',
    description: 'Цветочный букет иланг-иланга, дамасской розы и жасмина. Роскошь, вылитая во флакон.',
    price: 110,
    imageUrl: 'https://images.unsplash.com/photo-1590736704728-f4730bb30770?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.7,
    reviewCount: 1423,
    sizes: ['30 мл', '50 мл', '100 мл'],
  ),
  Product(
    id: 'local_7',
    name: 'Flowerbomb',
    brand: 'Viktor & Rolf',
    description: 'Взрыв цветов. Жасмин, роза, пачули и фрезия взрываются вместе, оставляя незабываемый шлейф.',
    price: 88,
    imageUrl: 'https://images.unsplash.com/photo-1566977776052-6e61e35bf9be?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.6,
    reviewCount: 987,
    sizes: ['30 мл', '50 мл', '90 мл'],
  ),
  Product(
    id: 'local_8',
    name: 'Light Blue',
    brand: 'Dolce & Gabbana',
    description: 'Средиземноморская свежесть. Яблоко, сицилийский лимон, бамбук и жасмин. Лёгкость итальянского лета.',
    price: 75,
    imageUrl: 'https://images.unsplash.com/photo-1594035910387-fea47794261f?w=400&auto=format&fit=crop',
    category: 'Женские',
    rating: 4.5,
    reviewCount: 743,
    sizes: ['25 мл', '50 мл', '100 мл'],
  ),

  // ─── МУЖСКИЕ ───────────────────────────────────────────────────────
  Product(
    id: 'local_9',
    name: 'Sauvage',
    brand: 'Dior',
    description: 'Свежий и мощный аромат. Бергамот, перец Сечуань, лаванда и амброксан. Воплощение мужской свободы.',
    price: 105,
    imageUrl: 'https://images.unsplash.com/photo-1585386959984-a4155224a1ad?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.8,
    reviewCount: 3980,
    sizes: ['60 мл', '100 мл', '200 мл'],
  ),
  Product(
    id: 'local_10',
    name: 'Bleu de Chanel',
    brand: 'Chanel',
    description: 'Древесный ароматический аромат. Цитрус, розовый перец и сандал. Аромат для мужчины, который сам определяет свой путь.',
    price: 120,
    imageUrl: 'https://images.unsplash.com/photo-1523293182086-7651a899d37f?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.8,
    reviewCount: 2823,
    sizes: ['50 мл', '100 мл', '150 мл'],
  ),
  Product(
    id: 'local_11',
    name: 'Acqua di Giò',
    brand: 'Giorgio Armani',
    description: 'Морской акватический аромат. Морской бриз, цитрус, розмарин и кедр. Аромат средиземноморского побережья.',
    price: 89,
    imageUrl: 'https://images.unsplash.com/photo-1528895191897-6d2efb6adaad?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.7,
    reviewCount: 1543,
    sizes: ['40 мл', '75 мл', '100 мл'],
  ),
  Product(
    id: 'local_12',
    name: 'Aventus',
    brand: 'Creed',
    description: 'Легенда парфюмерии. Ананас, берёза, мускус и ваниль. Символ успеха, власти и победы. Выбор лидеров.',
    price: 198,
    imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.9,
    reviewCount: 1298,
    sizes: ['50 мл', '100 мл'],
  ),
  Product(
    id: 'local_13',
    name: "Terre d'Hermès",
    brand: 'Hermès',
    description: 'Земля, воздух и огонь. Апельсин, грейпфрут, кремень и ветивер. Аромат, рождённый из природы.',
    price: 110,
    imageUrl: 'https://images.unsplash.com/photo-1547887537-6158d64c35b3?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.7,
    reviewCount: 876,
    sizes: ['50 мл', '100 мл', '200 мл'],
  ),
  Product(
    id: 'local_14',
    name: 'Boss Bottled',
    brand: 'Hugo Boss',
    description: 'Классика делового стиля. Яблоко, корица, сандал и ветивер. Аромат целеустремлённого мужчины.',
    price: 65,
    imageUrl: 'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.5,
    reviewCount: 1102,
    sizes: ['50 мл', '100 мл', '200 мл'],
  ),
  Product(
    id: 'local_15',
    name: '1 Million',
    brand: 'Paco Rabanne',
    description: 'Золотой, дерзкий, бесстрашный. Грейпфрут, мята, корица и кожа. Аромат-провокация для тех, кто играет по-крупному.',
    price: 95,
    imageUrl: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.6,
    reviewCount: 1765,
    sizes: ['50 мл', '100 мл'],
  ),
  Product(
    id: 'local_16',
    name: 'Cool Water',
    brand: 'Davidoff',
    description: 'Классический морской аромат. Лаванда, мята, кориандр и мускус. Освежающая свежесть с 1988 года.',
    price: 52,
    imageUrl: 'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab12?w=400&auto=format&fit=crop',
    category: 'Мужские',
    rating: 4.4,
    reviewCount: 654,
    sizes: ['40 мл', '75 мл', '125 мл'],
  ),

  // ─── УНИСЕКС ───────────────────────────────────────────────────────
  Product(
    id: 'local_17',
    name: 'Oud Wood',
    brand: 'Tom Ford',
    description: 'Редкий уд из Таиланда, сандал и розовый перец. Восточная роскошь в современном исполнении. Аромат для истинных ценителей.',
    price: 235,
    imageUrl: 'https://images.unsplash.com/photo-1595535873420-a599195b3f4a?w=400&auto=format&fit=crop',
    category: 'Унисекс',
    rating: 4.9,
    reviewCount: 932,
    sizes: ['30 мл', '50 мл'],
  ),
  Product(
    id: 'local_18',
    name: 'Black Orchid',
    brand: 'Tom Ford',
    description: 'Тёмный, роскошный, загадочный. Чёрная орхидея, трюфель, ваниль и пачули. Аромат тёмной ночи.',
    price: 155,
    imageUrl: 'https://images.unsplash.com/photo-1588776814546-1ffcf47267a5?w=400&auto=format&fit=crop',
    category: 'Унисекс',
    rating: 4.8,
    reviewCount: 721,
    sizes: ['30 мл', '50 мл', '100 мл'],
  ),
  Product(
    id: 'local_19',
    name: 'CK One',
    brand: 'Calvin Klein',
    description: 'Революционный аромат 1994 года. Бергамот, ананас, папайя и мускус. Свежесть без границ и правил.',
    price: 45,
    imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&auto=format&fit=crop',
    category: 'Унисекс',
    rating: 4.4,
    reviewCount: 2341,
    sizes: ['50 мл', '100 мл', '200 мл'],
  ),
  Product(
    id: 'local_20',
    name: 'Molecule 01',
    brand: 'Escentric Molecules',
    description: 'Просто изосупренол — синтетическая молекула, которая по-разному звучит на каждой коже. Ваш невидимый аромат.',
    price: 72,
    imageUrl: 'https://images.unsplash.com/photo-1592185122277-abb8c29fdb0c?w=400&auto=format&fit=crop',
    category: 'Унисекс',
    rating: 4.6,
    reviewCount: 488,
    sizes: ['30 мл', '50 мл', '100 мл'],
  ),
];

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Product> _filtered(String? category) {
    if (category == null || category == 'Все') return localProducts;
    return localProducts.where((p) => p.category == category).toList();
  }

  Stream<List<Product>> getProducts({String? category}) async* {
    yield _filtered(category);
    try {
      final snap = await _db
          .collection('products')
          .get()
          .timeout(const Duration(seconds: 6));
      if (snap.docs.isNotEmpty) {
        var list = snap.docs.map((d) => Product.fromFirestore(d)).toList();
        if (category != null && category != 'Все') {
          list = list.where((p) => p.category == category).toList();
        }
        yield list;
      }
    } catch (_) {}
  }

  Future<void> seedProducts() async {
    try {
      final snap = await _db
          .collection('products')
          .limit(1)
          .get()
          .timeout(const Duration(seconds: 5));
      if (snap.docs.isNotEmpty) return;
      final batch = _db.batch();
      for (final p in localProducts) {
        batch.set(_db.collection('products').doc(), p.toMap());
      }
      await batch.commit();
    } catch (_) {}
  }

  Future<String> createOrder(AppOrder order) async {
    final ref = await _db.collection('orders').add(order.toMap());
    return ref.id;
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _db.collection('orders').doc(orderId).update({'status': newStatus});
    } catch (_) {}
  }

  Stream<List<AppOrder>> getUserOrders(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => AppOrder.fromFirestore(d)).toList())
        .handleError((_) => <AppOrder>[]);
  }
}
