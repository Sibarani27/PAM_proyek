import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String token;
  final String userName;

  const DashboardScreen(
      {super.key, required this.token, required this.userName});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0; // 0 = Menu, 1 = Pesanan, 2 = Profil
  final Color primaryColor = const Color(0xFFA67C7C);

  // --- DATA DUMMY (Nanti diganti dengan API Laravel) ---
  
  // Data Menu
  final List<Map<String, dynamic>> _adminProducts = [
    {'id': 1, 'name': 'Burger', 'price': 'Rp23.000', 'icon': Icons.lunch_dining},
    {'id': 2, 'name': 'Pizza Slice', 'price': 'Rp16.000', 'icon': Icons.local_pizza},
    {'id': 3, 'name': 'Es Teh', 'price': 'Rp5.000', 'icon': Icons.local_drink},
  ];

  // Data Pesanan Masuk
  final List<Map<String, dynamic>> _incomingOrders = [
    {
      'id': '#ORD-001',
      'customer': 'Budi Santoso',
      'items': '2x Burger, 1x Es Teh',
      'total': 'Rp51.000',
      'status': 'Pending', // Status: Pending, Dimasak, Selesai
    },
    {
      'id': '#ORD-002',
      'customer': 'Siti Aminah',
      'items': '1x Pizza Slice',
      'total': 'Rp16.000',
      'status': 'Dimasak',
    },
  ];

  // --- FUNGSI LOGIKA ---

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _deleteProduct(String name) {
    // Nanti panggil API Delete disini
    setState(() {
      _adminProducts.removeWhere((item) => item['name'] == name);
    });
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$name berhasil dihapus")));
  }

  void _changeOrderStatus(int index) {
    // Logika sederhana ubah status: Pending -> Dimasak -> Selesai
    setState(() {
      String current = _incomingOrders[index]['status'];
      if (current == 'Pending') {
        _incomingOrders[index]['status'] = 'Dimasak';
      } else if (current == 'Dimasak') {
        _incomingOrders[index]['status'] = 'Selesai';
      }
    });
  }

  // --- BUILD UTAMA ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0
              ? "Kelola Menu"
              : (_selectedIndex == 1 ? "Daftar Pesanan" : "Profil Admin"),
          style: const TextStyle(fontFamily: 'serif', fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                // Disini nanti navigasi ke halaman Tambah Menu
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Fitur Tambah Menu (Next Step)")));
              },
            )
        ],
      ),
      
      // Body berganti sesuai Tab yang dipilih
      body: _buildBody(),

      // Navigasi Bawah
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // --- PILIHAN BODY ---
  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildMenuTab();
      case 1:
        return _buildOrdersTab();
      case 2:
        return _buildProfileTab();
      default:
        return _buildMenuTab();
    }
  }

  // 1. TAB KELOLA MENU
  Widget _buildMenuTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _adminProducts.length,
      itemBuilder: (context, index) {
        final item = _adminProducts[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(item['icon'], color: Colors.black),
            ),
            title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item['price']),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                     ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Edit Menu (Next Step)")));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteProduct(item['name']),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 2. TAB PESANAN MASUK
  Widget _buildOrdersTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _incomingOrders.length,
      itemBuilder: (context, index) {
        final order = _incomingOrders[index];
        Color statusColor;
        
        // Warna label status
        if (order['status'] == 'Pending') {
          statusColor = Colors.orange;
        } else if (order['status'] == 'Dimasak') {
          statusColor = Colors.blue;
        } else {
          statusColor = Colors.green;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order['id'], 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(
                        order['status'],
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    )
                  ],
                ),
                const Divider(),
                Text("Pelanggan: ${order['customer']}", style: TextStyle(color: Colors.grey[700])),
                const SizedBox(height: 5),
                Text("Menu: ${order['items']}", style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order['total'], 
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
                    
                    // Tombol Aksi (Update Status)
                    if (order['status'] != 'Selesai')
                    ElevatedButton(
                      onPressed: () => _changeOrderStatus(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 32),
                      ),
                      child: Text(order['status'] == 'Pending' ? "Masak" : "Selesai"),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  // 3. TAB PROFIL
  Widget _buildProfileTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: primaryColor,
            child: const Icon(Icons.admin_panel_settings, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text("Halo Admin, ${widget.userName}", 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text("Administrator Access", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () => logout(),
            icon: const Icon(Icons.logout),
            label: const Text("Logout"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
          )
        ],
      ),
    );
  }
}