import 'package:flutter/material.dart';
import '../widgets/custom_drawer.dart';
import '../database/db_helper.dart';
import '../models/product.dart';
import 'product_list_screen.dart';
import 'add_edit_product_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;

  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isVisible = false;
  int _totalProducts = 0;
  int _availableProducts = 0;
  int _lowStockProducts = 0;
  double _totalValue = 0.0;
  List<Product> _lowStockList = [];
  List<Product> _allProducts = [];

  @override
  void initState() {
    super.initState();
    _loadData();

    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _isVisible = true;
      });
    });
  }

  Future<void> _loadData() async {
    final dbHelper = DBHelper();
    final products = await dbHelper.getProducts();

    int total = products.length;
    int available = products.where((p) => p.quantity > 0).length;
    int lowStock = products.where((p) => p.quantity < 5 && p.quantity > 0).length;
    double totalValue = products.fold(0, (sum, p) => sum + (p.price * p.quantity));

    List<Product> lowStockList = products
        .where((p) => p.quantity < 5 && p.quantity > 0)
        .toList();

    setState(() {
      _allProducts = products;
      _totalProducts = total;
      _availableProducts = available;
      _lowStockProducts = lowStock;
      _totalValue = totalValue;
      _lowStockList = lowStockList;
    });
  }

  void _navigateTo(String route) async {
    if (route == 'add') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddEditProductScreen()),
      );
      _loadData();
    } else if (route == 'list') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProductListScreen()),
      );
      _loadData();
    } else if (route == 'profile') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfileScreen(username: widget.username),
        ),
      );
    }
  }

  Widget _buildPriceSummary(List<Product> products) {
    if (products.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'لا توجد منتجات لعرض ملخص الأسعار',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    Product highestPrice = products.reduce((a, b) => a.price > b.price ? a : b);
    Product lowestPrice = products.reduce((a, b) => a.price < b.price ? a : b);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.10),
            spreadRadius: 2,
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics, color: Colors.blue, size: 20),
              SizedBox(width: 6),
              Text(
                'ملخص الأسعار',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildPriceSummaryCard(
                title: 'أعلى سعر',
                value: '\$${highestPrice.price.toStringAsFixed(2)}',
                subtitle: highestPrice.name,
                color: Colors.red,
                icon: Icons.trending_up,
              ),
              const SizedBox(width: 8),
              _buildPriceSummaryCard(
                title: 'أقل سعر',
                value: '\$${lowestPrice.price.toStringAsFixed(2)}',
                subtitle: lowestPrice.name,
                color: Colors.green,
                icon: Icons.trending_down,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummaryCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.10),
              spreadRadius: 2,
              blurRadius: 4,
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.12), color.withOpacity(0.04)],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'مرحبا ${widget.username}',
          style: const TextStyle(color: Colors.white),
        ),

        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.lightBlue, Colors.purpleAccent],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
      drawer: CustomDrawer(username: widget.username),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.blue.shade200],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            children: [
              // البطاقة الرئيسية
              AnimatedOpacity(
                opacity: _isVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 800),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOut,
                  transform: Matrix4.identity()..scale(_isVisible ? 1.0 : 0.9),
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 4,
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.storefront,
                          size: 50,
                          color: Colors.blue[700],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'تطبيق إدارة المنتجات',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'لديك $_totalProducts منتجات في المخزون',
                        style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // الإحصائيات
              Row(
                children: [
                  _buildStatCard(
                    title: 'الكل',
                    value: '$_totalProducts',
                    icon: Icons.inventory,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    title: 'متوفر',
                    value: '$_availableProducts',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    title: 'القيمة',
                    value: '\$${_totalValue.toStringAsFixed(0)}',
                    icon: Icons.attach_money,
                    color: Colors.purple,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // الأزرار السريعة
              Row(
                children: [
                  _buildQuickActionButton(
                    icon: Icons.add,
                    label: 'إضافة',
                    color: Colors.blue,
                    onTap: () => _navigateTo('add'),
                  ),
                  const SizedBox(width: 8),
                  _buildQuickActionButton(
                    icon: Icons.list,
                    label: 'عرض الكل',
                    color: Colors.purple,
                    onTap: () => _navigateTo('list'),
                  ),
                  const SizedBox(width: 8),
                  _buildQuickActionButton(
                    icon: Icons.person,
                    label: 'بروفايل',
                    color: Colors.green,
                    onTap: () => _navigateTo('profile'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // تنبيه المخزون المنخفض
              if (_lowStockList.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange.shade300, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange[700], size: 20),
                          const SizedBox(width: 6),
                          Text(
                            'تنبيه: منتجات منخفضة المخزون',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange[800],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _lowStockList.length > 3 ? 3 : _lowStockList.length,
                        itemBuilder: (context, index) {
                          final product = _lowStockList[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${product.quantity} متبقي',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.red[700],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      if (_lowStockList.length > 3)
                        TextButton(
                          onPressed: () => _navigateTo('list'),
                          child: const Text('عرض الكل'),
                        ),
                    ],
                  ),
                ),
              if (_lowStockList.isEmpty && _totalProducts > 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.shade300, width: 1),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'جميع المنتجات متوفرة بكميات كافية',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // ملخص الأسعار
              _buildPriceSummary(_allProducts),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}