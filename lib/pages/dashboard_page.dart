import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/pages/settings_page.dart';
import 'package:flutter_application_1/pages/profile_page.dart';
import 'package:flutter_application_1/pages/detail_page.dart';
import '../model/product.dart';
import '../model/cart.dart';
import '../theme/colors.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';

class DashboardPage extends StatefulWidget {
  final String email;
  const DashboardPage({super.key, required this.email});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String searchQuery = "";
  String selectedCategory = "All";
  String userName = "";
  String userEmail = "";
  int _currentIndex = 0;

  final List<String> _categories = ["All", "Skincare", "Haircare", "Bodycare"];

  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      userName = prefs.getString('user_name') ?? widget.email.split('@')[0];
      userEmail = prefs.getString('user_email') ?? widget.email;
    });
  }

  final List<Product> products = [
    SkincareProduct(
      name: "Facial Wash - Wardah",
      price: 40000,
      icon: Icons.spa,
      imageAsset: "assets/wardah.jpg",
    ),
    SkincareProduct(
      name: "Moisturizer - Scarlett",
      price: 65000,
      icon: Icons.water_drop,
      imageAsset: "assets/scarlett.jpg",
    ),
    SkincareProduct(
      name: "Sunscreen - elformula",
      price: 98000,
      icon: Icons.wb_sunny,
      imageAsset: "assets/elformula.jpg",
    ),
    SkincareProduct(
      name: "Serum Vitamin C - Scarlett",
      price: 50000,
      icon: Icons.medical_services,
      imageAsset: "assets/serum_vitamin_c.jpg",
    ),
    HaircareProduct(
      name: "Shampoo - Makarizo",
      price: 30000,
      icon: Icons.shower,
      imageAsset: "assets/makarizo.jpg",
    ),
    HaircareProduct(
      name: "Hair Oil - Natur",
      price: 45000,
      icon: Icons.energy_savings_leaf,
      imageAsset: "assets/hairoil.jpg",
    ),
    HaircareProduct(
      name: "Hair Mask - Tresemme",
      price: 110000,
      icon: Icons.spa_outlined,
      imageAsset: "assets/hairmask.jpg",
    ),
    HaircareProduct(
      name: "Conditioner - Dove",
      price: 30000,
      icon: Icons.water,
      imageAsset: "assets/conditioner.jpg",
    ),
    BodycareProduct(
      name: "Body Lotion - Vaseline",
      price: 47000,
      icon: Icons.spa,
      imageAsset: "assets/vaseline.jpg",
    ),
    BodycareProduct(
      name: "Body Scrub - Purbasari",
      price: 25000,
      icon: Icons.cleaning_services,
      imageAsset: "assets/bodyscrub.jpg",
    ),
    BodycareProduct(
      name: "Hand Cream - The Body Shop",
      price: 120000,
      icon: Icons.pan_tool,
      imageAsset: "assets/handcream.jpg",
    ),
  ];

  void _onBottomNavTap(int index) {
    if (index == 0) {
      setState(() => _currentIndex = 0);
    } else if (index == 1) {
      Navigator.pushNamed(context, '/cart');
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfilePage(
            email: userEmail.isNotEmpty ? userEmail : widget.email,
            name: userName.isNotEmpty ? userName : widget.email.split('@')[0],
          ),
        ),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SettingsPage(
            email: userEmail.isNotEmpty ? userEmail : widget.email,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartModel>(context);
    final totalCartItems = cart.items.values.fold<int>(0, (a, b) => a + b);

    final filtered = products.where((p) {
      final q = searchQuery.toLowerCase();
      final matchesSearch = p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      final matchesCategory =
          selectedCategory == "All" || p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    final bestSellers = products.take(4).toList();

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      drawer: _buildDrawer(context),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: CustomScrollView(
              slivers: [
            // 1. Header with Logo, Greeting, and Cart Icon
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Builder(
                      builder: (ctx) => InkWell(
                        onTap: () => Scaffold.of(ctx).openDrawer(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(
                            Icons.menu_rounded,
                            color: AppColors.mainText,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipOval(
                      child: Image.asset(
                        "assets/logo.jpg",
                        height: 40,
                        width: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 40,
                          width: 40,
                          color: AppColors.secondaryBackground,
                          child: const Icon(
                            Icons.spa_outlined,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hello, ${userName.isNotEmpty ? userName : 'Beauty'}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodyStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          Text(
                            "Luminé Care",
                            style: AppTheme.headingStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mainText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pushNamed(context, '/cart'),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: AppColors.mainText,
                              size: 22,
                            ),
                          ),
                        ),
                        if (totalCartItems > 0)
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                totalCartItems.toString(),
                                style: AppTheme.bodyStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 2. Modern Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => searchQuery = val),
                    style: AppTheme.bodyStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "Search skincare, haircare, bodycare...",
                      hintStyle: AppTheme.bodyStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.secondary,
                        size: 22,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
            ),

            // 3. Promotional Banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "CURATED RITUAL",
                                style: AppTheme.bodyStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondary,
                                ).copyWith(letterSpacing: 1.2),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Elevate Your\nDaily Glow",
                              style: AppTheme.headingStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.mainText,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Gentle botanicals for radiant skin & hair.",
                              style: AppTheme.bodyStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          "assets/serum_vitamin_c.jpg",
                          width: 90,
                          height: 110,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 90,
                            height: 110,
                            color: AppColors.cardBackground,
                            child: const Icon(
                              Icons.spa_outlined,
                              color: AppColors.primary,
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Category Horizontal
            SliverToBoxAdapter(
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            cat,
                            style: AppTheme.bodyStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.mainText,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // 5. Section Best Sellers (only when not searching)
            if (searchQuery.isEmpty && selectedCategory == "All") ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: SectionHeader(
                    title: "Best Sellers",
                    subtitle: "Most loved essentials by our community",
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 235,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: bestSellers.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final product = bestSellers[index];
                      return SizedBox(
                        width: 160,
                        child: ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPage(product: product),
                              ),
                            );
                          },
                          onAddToCart: () {
                            cart.add(product);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("${product.name} added to cart"),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],

            // 6. All Products Header & Two-Column Grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: SectionHeader(
                  title: selectedCategory == "All"
                      ? "All Products"
                      : selectedCategory,
                  subtitle: "${filtered.length} items available",
                ),
              ),
            ),

            if (filtered.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "No products found",
                          style: AppTheme.bodyStyle(
                            fontSize: 14,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.crossAxisExtent;
                    int crossAxisCount = 2;
                    if (width >= 1200) {
                      crossAxisCount = 4;
                    } else if (width >= 600) {
                      crossAxisCount = 3;
                    }

                    final double mainAxisExtent = width >= 900 ? 290 : 265;

                    return SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        mainAxisExtent: mainAxisExtent,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = filtered[index];
                          return ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailPage(product: product),
                                ),
                              );
                            },
                            onAddToCart: () {
                              cart.add(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("${product.name} added to cart"),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                          );
                        },
                        childCount: filtered.length,
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
          ),
        ),
      ),

      // 7. Consistent Bottom Navigation
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onBottomNavTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.cardBackground,
          elevation: 0,
          iconSize: 24,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.secondary,
          selectedLabelStyle: AppTheme.bodyStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: AppTheme.bodyStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag_rounded),
              label: "Cart",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: "Profile",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: "Settings",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.primaryBackground,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipOval(
                    child: Image.asset(
                      "assets/logo.jpg",
                      height: 56,
                      width: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.spa_outlined,
                        size: 40,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userName.isNotEmpty ? userName : "Luminé Member",
                    style: AppTheme.headingStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userEmail.isNotEmpty ? userEmail : widget.email,
                    style: AppTheme.bodyStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _drawerItem(
                    icon: Icons.home_outlined,
                    title: "Home",
                    onTap: () => Navigator.pop(context),
                  ),
                  _drawerItem(
                    icon: Icons.shopping_bag_outlined,
                    title: "Shopping Cart",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/cart');
                    },
                  ),
                  _drawerItem(
                    icon: Icons.person_outline_rounded,
                    title: "Profile",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfilePage(
                            email: userEmail.isNotEmpty
                                ? userEmail
                                : widget.email,
                            name: userName.isNotEmpty
                                ? userName
                                : widget.email.split('@')[0],
                          ),
                        ),
                      );
                    },
                  ),
                  _drawerItem(
                    icon: Icons.settings_outlined,
                    title: "Settings",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SettingsPage(
                            email: userEmail.isNotEmpty
                                ? userEmail
                                : widget.email,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _drawerItem(
                    icon: Icons.devices_outlined,
                    title: "Device Info",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/device_info');
                    },
                  ),
                  _drawerItem(
                    icon: Icons.storage_outlined,
                    title: "Shared Preferences",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/shared');
                    },
                  ),
                  _drawerItem(
                    icon: Icons.feedback_outlined,
                    title: "Feedback",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/feedback');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary, size: 22),
      title: Text(
        title,
        style: AppTheme.bodyStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.mainText,
        ),
      ),
      onTap: onTap,
    );
  }
}
