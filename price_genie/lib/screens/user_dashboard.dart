import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:fl_chart/fl_chart.dart';
import '../local_stores_page.dart';
import '../online_page.dart';
import '../widgets/ai_chatbot.dart';
import 'category_page.dart';
import 'login_page.dart';

class UserDashboard extends StatefulWidget {
  final String username;

  const UserDashboard({
    super.key,
    required this.username,
  });

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  String selectedMenu = "Home";

  // ================= SEARCH =================
  final TextEditingController searchController = TextEditingController();
  List allProducts = [];
  List searchResults = [];

  // ================= RECENTLY VIEWED =================
  List recentlyViewed = [];

  // ================= ANALYTICS =================
  int totalSearches = 0;
  Map<String, int> categoryCount = {
    "electronics": 0,
    "fashion": 0,
    "grocery": 0,
    "beauty": 0,
    "books": 0,
    "toys": 0,
  };

  late stt.SpeechToText speech;
  bool isListening = false;

  // ================= NOTIFICATIONS =================
  List<Map<String, dynamic>> notifications = [];

  // ================= SETTINGS =================
  bool darkMode = false;
  bool voiceSearchEnabled = true;
  bool notificationEnabled = true;
  bool analyticsEnabled = true;

  // ================= CATEGORY LIST =================
  final List<Map<String, dynamic>> categories = [
    {"name": "fashion", "icon": Icons.checkroom, "color": Colors.pink},
    {"name": "grocery", "icon": Icons.local_grocery_store, "color": Colors.green},
    {"name": "beauty", "icon": Icons.face, "color": Colors.orange},
    {"name": "electronics", "icon": Icons.devices, "color": Colors.blue},
    {"name": "books", "icon": Icons.book, "color": Colors.purple},
    {"name": "toys", "icon": Icons.toys, "color": Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    speech = stt.SpeechToText();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    speech.stop();
    super.dispose();
  }

  // ================= LOAD PRODUCTS =================
  Future<void> loadProducts() async {
    List loadedProducts = [];
    List<String> files = [
      "electronics",
      "fashion",
      "grocery",
      "beauty",
      "books",
      "toys",
    ];

    for (String file in files) {
      try {
        final response = await rootBundle.loadString("assets/$file.json");
        final data = json.decode(response);

        for (var product in data["products"]) {
          product["category"] = file;
          loadedProducts.add(product);
        }
      } catch (e) {
        debugPrint("Error loading $file");
      }
    }

    setState(() {
      allProducts = loadedProducts;
      notifications = loadedProducts.take(5).map((product) {
        return {
          "title": product["name"],
          "message": "New product added in ${product["category"]}",
          "time": "Just now",
        };
      }).toList();
    });
  }

  // ================= SEARCH PRODUCTS =================
  void searchProducts(String query) {
    if (query.isEmpty) {
      setState(() {
        searchResults = [];
      });
      return;
    }

    if (analyticsEnabled) {
      totalSearches++;
    }

    final results = allProducts.where((product) {
      final name = product["name"].toString().toLowerCase();
      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      searchResults = results;
    });
  }

  // ================= RECENTLY VIEWED =================
  void addToRecentlyViewed(Map product) {
    setState(() {
      recentlyViewed.removeWhere((item) => item["name"] == product["name"]);
      recentlyViewed.insert(0, product);

      if (recentlyViewed.length > 10) {
        recentlyViewed.removeLast();
      }

      if (analyticsEnabled) {
        String category = product["category"] ?? "electronics";
        categoryCount[category] = (categoryCount[category] ?? 0) + 1;
      }
    });
  }

  // ================= TOP CATEGORY =================
  String getMostSearchedCategory() {
    String topCategory = "electronics";
    int max = 0;

    categoryCount.forEach((key, value) {
      if (value > max) {
        max = value;
        topCategory = key;
      }
    });

    return topCategory.toUpperCase();
  }

  // ================= VOICE SEARCH =================
  void startListening() async {
    if (!voiceSearchEnabled) return;

    if (!isListening) {
      bool available = await speech.initialize();
      if (available) {
        setState(() {
          isListening = true;
        });

        speech.listen(
          onResult: (result) {
            setState(() {
              searchController.text = result.recognizedWords;
              searchProducts(result.recognizedWords);
            });

            if (result.finalResult) {
              setState(() {
                isListening = false;
              });
              speech.stop();
            }
          },
        );
      }
    } else {
      setState(() {
        isListening = false;
      });
      speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = darkMode;
    Color txtColor = isDark ? Colors.white : Colors.black87;
    Color cardBg = isDark ? const Color(0xFF2D2D2D) : Colors.white;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F6FA),

      // ================= CHATBOT =================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6C63FF),
        child: const Icon(Icons.smart_toy, color: Colors.white),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) {
              return Dialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                child: const SizedBox(
                  width: 400,
                  height: 550,
                  child: AIChatBot(),
                ),
              );
            },
          );
        },
      ),

      body: Row(
        children: [
          // ================= SIDEBAR =================
          Container(
            width: 240,
            color: const Color(0xFF6C63FF),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 40, color: Color(0xFF6C63FF)),
                ),
                const SizedBox(height: 15),
                Text(
                  widget.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 35),
                _navItem(Icons.home, "Home"),
                _navItem(Icons.history, "Recently Viewed"),
                _navItem(Icons.analytics, "Analytics"),
                _navItem(Icons.category, "Category"),
                _navItem(Icons.notifications, "Notification"),
                _navItem(Icons.settings, "Settings"),
                _navItem(Icons.help, "Help Center"),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        SharedPreferences prefs = await SharedPreferences.getInstance();
                        await prefs.setBool("isLoggedIn", false);
                        if (!mounted) return;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF6C63FF),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),

          // ================= MAIN CONTENT =================
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(25),
              child: selectedMenu == "Category"
                  ? _buildCategoryGrid()
                  : selectedMenu == "Help Center"
                  ? _buildHelpCenter()
                  : selectedMenu == "Recently Viewed"
                  ? _buildRecentlyViewed()
                  : selectedMenu == "Analytics"
                  ? _buildAnalytics()
                  : selectedMenu == "Notification"
                  ? _buildNotifications()
                  : selectedMenu == "Settings"
                  ? _buildSettings()
                  : _buildHomeContent(),
            ),
          ),
        ],
      ),
    );
  }

  // ================= NAV ITEM =================
  Widget _navItem(IconData icon, String title) {
    bool isSelected = selectedMenu == title;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
        leading: Icon(icon, color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        onTap: () {
          setState(() {
            selectedMenu = title;
          });
        },
      ),
    );
  }

  // ================= HOME CONTENT =================
  Widget _buildHomeContent() {
    bool isDark = darkMode;
    Color cardBg = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    Color txtColor = isDark ? Colors.white : Colors.black87;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SEARCH BAR
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
            ),
            child: TextField(
              controller: searchController,
              onChanged: searchProducts,
              style: TextStyle(color: txtColor),
              decoration: InputDecoration(
                hintText: "Search products...",
                hintStyle: TextStyle(color: txtColor.withOpacity(0.6)),
                border: InputBorder.none,
                prefixIcon: Icon(Icons.search, color: txtColor.withOpacity(0.7)),
                suffixIcon: IconButton(
                  icon: Icon(
                    isListening ? Icons.mic : Icons.mic_none,
                    color: const Color(0xFF6C63FF),
                  ),
                  onPressed: voiceSearchEnabled ? startListening : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // SEARCH RESULTS
          if (searchResults.isNotEmpty)
            SizedBox(
              height: 300,
              child: ListView.builder(
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final product = searchResults[index];
                  return Card(
                    color: cardBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          product["image"] ?? '',
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 55,
                              height: 55,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image),
                            );
                          },
                        ),
                      ),
                      title: Text(product["name"] ?? '', style: TextStyle(color: txtColor)),
                      subtitle: Text("₹${product["amazon_price"]}", style: TextStyle(color: txtColor.withOpacity(0.7))),
                      trailing: Icon(Icons.arrow_forward_ios, size: 18, color: txtColor),
                      onTap: () {
                        addToRecentlyViewed(product);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryPage(category: product["category"]),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 30),

          Row(
            children: [
              Expanded(child: _infoCard("Orders Completed", "300K", Colors.green)),
              const SizedBox(width: 18),
              Expanded(child: _infoCard("Pending Orders", "10K", Colors.deepPurple)),
              const SizedBox(width: 18),
              Expanded(child: _infoCard("Cancelled", "3K", Colors.redAccent)),
            ],
          ),
          const SizedBox(height: 35),

          Text(
            "Welcome back, ${widget.username} 👋",
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: txtColor),
          ),
          const SizedBox(height: 10),
          const Text(
            "Find best deals from online & local stores",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 35),

          // ================= ACTION CARDS =================
          Row(
            children: [
              Expanded(
                child: _actionCard(
                  title: "Local Stores",
                  subtitle: "Search nearby shops",
                  icon: Icons.store,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LocalStoresPage()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 25),
              Expanded(
                child: _actionCard(
                  title: "Online",
                  subtitle: "Compare online prices",
                  icon: Icons.shopping_cart,
                  color: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OnlinePage()),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= INFO CARD =================
  Widget _infoCard(String title, String data, Color accentColor) {
    bool isDark = darkMode;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            data,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: accentColor),
          ),
        ],
      ),
    );
  }

  // ================= ACTION CARD =================
  Widget _actionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    bool isDark = darkMode;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= RECENTLY VIEWED PAGE =================
  Widget _buildRecentlyViewed() {
    bool isDark = darkMode;
    Color cardBg = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    Color txtColor = isDark ? Colors.white : Colors.black87;

    if (recentlyViewed.isEmpty) {
      return const Center(
        child: Text(
          "No recently viewed products",
          style: TextStyle(fontSize: 20, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: recentlyViewed.length,
      itemBuilder: (context, index) {
        final product = recentlyViewed[index];
        return Card(
          color: cardBg,
          margin: const EdgeInsets.only(bottom: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                product["image"] ?? '',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image),
                  );
                },
              ),
            ),
            title: Text(product["name"] ?? '', style: TextStyle(color: txtColor)),
            subtitle: Text("₹${product["amazon_price"]}", style: TextStyle(color: txtColor.withOpacity(0.7))),
          ),
        );
      },
    );
  }

  // ================= CATEGORY GRID =================
  Widget _buildCategoryGrid() {
    bool isDark = darkMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Categories",
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 25),
        Expanded(
          child: GridView.builder(
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: 1.3,
            ),
            itemBuilder: (context, index) {
              final cat = categories[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryPage(category: cat["name"]),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: cat["color"].withOpacity(0.1),
                        child: Icon(cat["icon"], color: cat["color"], size: 32),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        cat["name"].toString().toUpperCase(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= ANALYTICS PAGE =================
  Widget _buildAnalytics() {
    bool isDark = darkMode;
    Color cardBg = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    Color txtColor = isDark ? Colors.white : Colors.black87;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Analytics Dashboard",
            style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: txtColor),
          ),
          const SizedBox(height: 30),

          // TOP CARDS
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.8,
            children: [
              _analyticsCard("Total Searches", totalSearches.toString(), Icons.search, Colors.blue),
              _analyticsCard("Recently Viewed", recentlyViewed.length.toString(), Icons.history, Colors.orange),
              _analyticsCard("Products Loaded", allProducts.length.toString(), Icons.shopping_cart, Colors.green),
              _analyticsCard("Top Category", getMostSearchedCategory(), Icons.category, Colors.purple),
            ],
          ),
          const SizedBox(height: 30),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LINE CHART
              Expanded(
                flex: 2,
                child: Container(
                  height: 420,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Search Trend",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: txtColor),
                      ),
                      const SizedBox(height: 25),
                      Expanded(
                        child: LineChart(
                          LineChartData(
                            backgroundColor: cardBg,
                            gridData: const FlGridData(
                              show: true,
                              drawVerticalLine: true,
                              horizontalInterval: 1,
                              verticalInterval: 1,
                            ),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 28,
                                  getTitlesWidget: (val, meta) => Text(val.toInt().toString(), style: TextStyle(color: txtColor.withOpacity(0.6))),
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (val, meta) => Text(val.toInt().toString(), style: TextStyle(color: txtColor.withOpacity(0.6))),
                                ),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            minX: 0,
                            maxX: 4,
                            minY: 0,
                            maxY: 6,
                            lineBarsData: [
                              LineChartBarData(
                                spots: [
                                  const FlSpot(0, 1),
                                  const FlSpot(1, 3),
                                  const FlSpot(2, 2),
                                  const FlSpot(3, 5),
                                  FlSpot(4, totalSearches == 0 ? 1 : totalSearches.toDouble()),
                                ],
                                isCurved: true,
                                color: Colors.blue,
                                barWidth: 5,
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.blue.withOpacity(0.1),
                                ),
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 25),

              // PIE CHART
              Expanded(
                child: Container(
                  height: 420,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Category Distribution",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: txtColor),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            centerSpaceRadius: 45,
                            sectionsSpace: 4,
                            sections: [
                              PieChartSectionData(
                                value: (categoryCount["electronics"] ?? 0).toDouble() == 0 ? 1 : (categoryCount["electronics"]!).toDouble(),
                                color: Colors.blue,
                                radius: 70,
                                title: "Electronics",
                                titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              PieChartSectionData(
                                value: (categoryCount["fashion"] ?? 0).toDouble() == 0 ? 1 : (categoryCount["fashion"]!).toDouble(),
                                color: Colors.pink,
                                radius: 70,
                                title: "Fashion",
                                titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              PieChartSectionData(
                                value: (categoryCount["grocery"] ?? 0).toDouble() == 0 ? 1 : (categoryCount["grocery"]!).toDouble(),
                                color: Colors.green,
                                radius: 70,
                                title: "Grocery",
                                titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              PieChartSectionData(
                                value: (categoryCount["beauty"] ?? 0).toDouble() == 0 ? 1 : (categoryCount["beauty"]!).toDouble(),
                                color: Colors.orange,
                                radius: 70,
                                title: "Beauty",
                                titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= ANALYTICS CARD =================
  Widget _analyticsCard(String title, String value, IconData icon, Color color) {
    bool isDark = darkMode;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= NOTIFICATIONS PAGE =================
  Widget _buildNotifications() {
    bool isDark = darkMode;
    Color cardBg = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    Color txtColor = isDark ? Colors.white : Colors.black87;

    if (!notificationEnabled || notifications.isEmpty) {
      return const Center(
        child: Text("No new notifications", style: TextStyle(fontSize: 20, color: Colors.grey)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Notifications", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: txtColor)),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final note = notifications[index];
              return Card(
                color: cardBg,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF6C63FF),
                    child: Icon(Icons.local_offer, color: Colors.white, size: 20),
                  ),
                  title: Text(note["title"] ?? '', style: TextStyle(fontWeight: FontWeight.bold, color: txtColor)),
                  subtitle: Text(note["message"] ?? '', style: TextStyle(color: txtColor.withOpacity(0.7))),
                  trailing: Text(note["time"] ?? '', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= SETTINGS PAGE =================
  Widget _buildSettings() {
    bool isDark = darkMode;
    Color txtColor = isDark ? Colors.white : Colors.black87;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Settings", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: txtColor)),
        const SizedBox(height: 30),
        _settingsSwitch("Dark Mode", "Adjust screen brightness visualization", darkMode, (val) {
          setState(() => darkMode = val);
        }),
        _settingsSwitch("Voice Search", "Enable device voice commands inside inputs", voiceSearchEnabled, (val) {
          setState(() => voiceSearchEnabled = val);
        }),
        _settingsSwitch("App Notifications", "Receive push alerts for product catalogs", notificationEnabled, (val) {
          setState(() => notificationEnabled = val);
        }),
        _settingsSwitch("Data Analytics tracking", "Compile counts of categories and logs", analyticsEnabled, (val) {
          setState(() => analyticsEnabled = val);
        }),
      ],
    );
  }

  Widget _settingsSwitch(String title, String subtitle, bool currentVal, ValueChanged<bool> onChange) {
    bool isDark = darkMode;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: SwitchListTile(
        activeColor: const Color(0xFF6C63FF),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        value: currentVal,
        onChanged: onChange,
      ),
    );
  }

  // ================= HELP CENTER PAGE =================
  Widget _buildHelpCenter() {
    bool isDark = darkMode;
    Color cardBg = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    Color txtColor = isDark ? Colors.white : Colors.black87;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Help Center", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: txtColor)),
        const SizedBox(height: 10),
        const Text("Got questions? We have engineered quick answers.", style: TextStyle(color: Colors.grey, fontSize: 16)),
        const SizedBox(height: 30),
        Expanded(
          child: ListView(
            children: [
              _faqTile("How does smart local store comparison function?", "Our engine looks into your local coordinates mapping against store inventories to supply automated live pricing structures.", cardBg, txtColor),
              _faqTile("Can I look up items using voice commands?", "Absolutely! Toggle 'Voice Search' in settings and click the active microphone symbol right inside the top context search panel.", cardBg, txtColor),
              _faqTile("Is my tracking statistics data secure?", "All dashboard calculations remain encapsulated within local device state constraints via state management layers.", cardBg, txtColor),
            ],
          ),
        )
      ],
    );
  }

  Widget _faqTile(String q, String a, Color bg, Color txt) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        iconColor: const Color(0xFF6C63FF),
        collapsedIconColor: txt.withOpacity(0.6),
        title: Text(q, style: TextStyle(fontWeight: FontWeight.bold, color: txt)),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
            child: Text(a, style: TextStyle(color: txt.withOpacity(0.8), height: 1.4)),
          )
        ],
      ),
    );
  }
}