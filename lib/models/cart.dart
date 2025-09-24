import 'package:flutter/foundation.dart';
import 'package:provider_shopper/models/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartModel extends ChangeNotifier {
  static const _cartItemsKey = 'cart_items';
  late CatalogModel _catalog;
  final List<int> _itemIds = [];

  CartModel() {
    _loadCart();
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final savedItems = prefs.getStringList(_cartItemsKey);
    print('DEBUG: Memuat keranjang...');
    if (savedItems != null) {
      _itemIds.clear();
      _itemIds.addAll(savedItems.map((id) => int.parse(id)));
      print('DEBUG: Data keranjang berhasil dimuat: $_itemIds');
    } else {
      print('DEBUG: Tidak ada data keranjang yang tersimpan.');
    }
    notifyListeners();
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsToSave = _itemIds.map((id) => id.toString()).toList();
    print('DEBUG: Menyimpan keranjang: $itemsToSave');
    await prefs.setStringList(_cartItemsKey, itemsToSave);
    print('DEBUG: Keranjang berhasil disimpan.');
  }

  CatalogModel get catalog => _catalog;

  set catalog(CatalogModel newCatalog) {
    _catalog = newCatalog;
    notifyListeners();
  }

  List<Item> get items => _itemIds.map((id) => _catalog.getById(id)).toList();

  int get totalPrice =>
      items.fold(0, (total, current) => total + current.price);

  // ==== PERUBAHAN DI SINI ====
  Future<void> add(Item item) async {
    // Jadikan 'async'
    _itemIds.add(item.id);
    await _saveCart(); // 'await' proses simpan sampai selesai
    notifyListeners();
  }

  // ==== DAN DI SINI ====
  Future<void> remove(Item item) async {
    // Jadikan 'async'
    _itemIds.remove(item.id);
    await _saveCart(); // 'await' proses simpan sampai selesai
    notifyListeners();
  }
}
