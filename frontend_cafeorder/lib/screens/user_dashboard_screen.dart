import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';

// --- MODEL DATA ---
class Product {
  final String name;
  final String price;
  final IconData icon;
  final String category;
  bool isFavorite; // <--- Pastikan ini ada

  Product({
    required this.name,
    required this.price,
    required this.icon,
    required this.category,
    this.isFavorite = false, // <--- PENTING! Harus ada '= false'
  });
}

class UserDashboardScreen extends StatefulWidget {
  final String token;
  final String userName;

  const UserDashboardScreen({
    super.key,
    required this.token,
    required this.userName,
  });

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  // State Navigasi (2 = Home)
  int _selectedIndex = 2; 
  
  // State Kategori
  String _selectedCategory = 'Makanan';

  // --- DATA DUMMY ---
  final List<Product> _allProducts = [
    Product(name: 'Burger', price: 'Rp23.000', icon: Icons.lunch_dining, category: 'Makanan'),
    Product(name: 'Pizza Slice', price: 'Rp16.000', icon: Icons.local_pizza, category: 'Makanan'),
    Product(name: 'French Fries', price: 'Rp15.000', icon: Icons.rice_bowl, category: 'Makanan'),
    Product(name: 'Salad', price: 'Rp16.000', icon: Icons.eco, category: 'Makanan'),
    Product(name: 'Croissant', price: 'Rp12.000', icon: Icons.bakery_dining, category: 'Makanan'),
    Product(name: 'Noodle', price: 'Rp18.000', icon: Icons.ramen_dining, category: 'Makanan'),
    Product(name: 'Es Teh', price: 'Rp5.000', icon: Icons.local_drink, category: 'Minuman'),
    Product(name: 'Kopi', price: 'Rp10.000', icon: Icons.coffee, category: 'Minuman'),
  ];

  // Filter untuk Tab Home (Berdasarkan Kategori)
  List<Product> get _filteredProducts {
    return _allProducts.where((p) => p.category == _selectedCategory).toList();
  }

  // Filter untuk Tab Favorit (Yang dibintangi saja)
  List<Product> get _favoriteProducts {
    return _allProducts.where((p) => p.isFavorite).toList();
  }

  // Fungsi Toggle Favorit
  void _toggleFavorite(Product product) {
    setState(() {
      product.isFavorite = !product.isFavorite;
    });
  }

  // Fungsi Logout
  Future<void> logout() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Anda yakin ingin keluar akun?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.remove('token');
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text("Ya, Keluar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        // LOGIKA GANTI HALAMAN UTAMA
        child: _buildBodyContent(),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  // --- PILIHAN LOGIKA TAMPILAN ---
  Widget _buildBodyContent() {
    switch (_selectedIndex) {
      case 0: // Tab Menu Kiri
      case 2: // Tab Home Tengah
        return _buildMenuContent(); // Tampilkan Menu Biasa
      case 1: // Tab Favorit
        return _buildFavoritesContent(); // Tampilkan Khusus Favorit
      case 4: // Tab Saya
        return _buildProfileContent(); // Tampilkan Profil
      default:
        return _buildMenuContent();
    }
  }

  // 1. TAMPILAN MENU UTAMA (HOME)
  Widget _buildMenuContent() {
    final Color primaryColor = const Color(0xFFA67C7C);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Center(
          child: Text(
            "Menu Cafe",
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildCategoryTab("Promo", primaryColor),
              _buildCategoryTab("Makanan", primaryColor),
              _buildCategoryTab("Minuman", primaryColor),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Divider(thickness: 1, color: Colors.grey),
        Padding(
          padding: const EdgeInsets.only(left: 20.0, top: 10.0, bottom: 10.0),
          child: Text(
            _selectedCategory,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 24,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: _filteredProducts.isEmpty 
          ? const Center(child: Text("Menu tidak ditemukan"))
          : GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: _filteredProducts.length,
            itemBuilder: (context, index) {
              final product = _filteredProducts[index];
              return _buildProductCard(product);
            },
          ),
        ),
      ],
    );
  }

  // 2. TAMPILAN FAVORIT (BARU)
  Widget _buildFavoritesContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Center(
          child: Text(
            "Menu Favorit",
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Divider(thickness: 1, color: Colors.grey),
        Expanded(
          child: _favoriteProducts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.star_border, size: 80, color: Colors.grey),
                      SizedBox(height: 10),
                      Text("Belum ada menu favorit", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: _favoriteProducts.length,
                  itemBuilder: (context, index) {
                    final product = _favoriteProducts[index];
                    return _buildProductCard(product);
                  },
                ),
        ),
      ],
    );
  }

  // 3. TAMPILAN PROFIL
  Widget _buildProfileContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Profil Saya",
              style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFA67C7C), width: 3),
              ),
              child: const Icon(Icons.person, size: 80, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Text(widget.userName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text("Pelanggan Setia", style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 50),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => logout(),
                icon: const Icon(Icons.logout),
                label: const Text("KELUAR AKUN"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA67C7C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildProductCard(Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(10), // Sedikit rounded
        ),
        // Gunakan Stack agar bisa menumpuk Ikon Bintang di atas Kartu
        child: Stack(
          children: [
            // 1. Konten Utama (Tengah)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.rectangle,
                    ),
                    child: Icon(product.icon, size: 50, color: Colors.black),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      product.price,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Ikon Favorit (Pojok Kanan Atas)
            Positioned(
              top: 5,
              right: 5,
              child: GestureDetector(
                onTap: () => _toggleFavorite(product),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    product.isFavorite ? Icons.star : Icons.star_border,
                    color: product.isFavorite ? Colors.orange : Colors.grey,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTab(String title, Color activeColor) {
    final bool isSelected = _selectedCategory == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = title;
          if (_selectedIndex == 1 || _selectedIndex == 4) _selectedIndex = 2; // Auto balik ke Home
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.menu_book_outlined, "Menu", 0),
          _buildNavItem(
             _selectedIndex == 1 ? Icons.star : Icons.star_border, // Ikon berubah kalau aktif
             "Menu Fav", 
             1
          ),
          GestureDetector(
            onTap: () => _onItemTapped(2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 2),
                    color: _selectedIndex == 2 ? Colors.grey[100] : Colors.white,
                  ),
                  child: const Icon(Icons.home_outlined, size: 30, color: Colors.black),
                ),
                const SizedBox(height: 4),
                const Text("Home", style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          _buildNavItem(Icons.notifications_none, "Notification", 3),
          _buildNavItem(Icons.person_outline, "Saya", 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: _selectedIndex == index ? Colors.black : Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: _selectedIndex == index ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}