import 'package:flutter/material.dart';
import 'user_dashboard_screen.dart'; // Import ini agar bisa baca Class Product

class ProductDetailScreen extends StatefulWidget {
  final Product product; // Kita menerima data produk yang diklik

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1; // Default jumlah pesan 1

  void _incrementQuantity() {
    setState(() {
      _quantity++;
    });
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Warna utama (Coklat/Mauve)
    final Color primaryColor = const Color(0xFFA67C7C);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Detail Pesanan",
          style: TextStyle(color: Colors.black, fontFamily: 'serif'),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. GAMBAR PRODUK BESAR
          Container(
            width: double.infinity,
            height: 250,
            color: const Color(0xFFF5F5F5), // Background abu
            child: Center(
              child: Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.product.icon, size: 80, color: Colors.black),
              ),
            ),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(25.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. NAMA & HARGA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.product.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                        ),
                      ),
                      Text(
                        widget.product.price,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 3. DESKRIPSI (Dummy dulu)
                  const Text(
                    "Deskripsi",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Nikmati kelezatan ${widget.product.name} yang dibuat dengan bahan-bahan pilihan terbaik. Cocok untuk menemani waktu santai anda.",
                    style: const TextStyle(color: Colors.grey, height: 1.5),
                  ),
                  
                  const Spacer(), // Dorong elemen bawah ke paling bawah

                  // 4. PENGATUR JUMLAH (Quantity)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Tombol Kurang
                      _buildQtyButton(Icons.remove, _decrementQuantity),
                      
                      // Angka Jumlah
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25.0),
                        child: Text(
                          "$_quantity",
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                      
                      // Tombol Tambah
                      _buildQtyButton(Icons.add, _incrementQuantity),
                    ],
                  ),
                  
                  const SizedBox(height: 30),

                  // 5. TOMBOL TAMBAH KE KERANJANG
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        // NANTI DISINI LOGIKA SIMPAN KE KERANJANG
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("$_quantity ${widget.product.name} ditambahkan ke pesanan")),
                        );
                        Navigator.pop(context); // Kembali ke menu setelah pesan
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        "TAMBAH PESANAN",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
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

  // Widget kecil untuk tombol +/-
  Widget _buildQtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}