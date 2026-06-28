import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/category_page.dart';

class OnlinePage extends StatefulWidget {
  const OnlinePage({super.key});

  @override
  State<OnlinePage> createState() => _OnlinePageState();
}

class _OnlinePageState extends State<OnlinePage> {
  List products = [];
  List filteredProducts = [];

  TextEditingController searchController =
  TextEditingController();

  // 🔥 LOAD PRODUCTS
  Future<void> loadProducts() async {
    final response =
    await rootBundle.loadString('assets/products.json');

    final data = json.decode(response);

    setState(() {
      products = data["products"];
      filteredProducts = products;
    });
  }

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // 🔍 SEARCH PRODUCTS
  void searchProducts(String query) {
    final results = products.where((product) {
      final name =
      product["name"].toString().toLowerCase();

      return name.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredProducts = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // 🔥 APPBAR
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        title: const Text(
          "Price Genie",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // 🔍 SEARCH BAR
            TextField(
              controller: searchController,
              onChanged: searchProducts,

              decoration: InputDecoration(
                hintText: "Search product",

                filled: true,
                fillColor: Colors.white,

                prefixIcon:
                const Icon(Icons.search),

                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(14),

                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // 📂 CATEGORY SECTION
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,

              children: [

                _category(
                  "Electronics",
                  Icons.devices,
                  "electronics",
                ),

                _category(
                  "Fashion",
                  Icons.checkroom,
                  "fashion",
                ),

                _category(
                  "Grocery",
                  Icons.shopping_cart,
                  "grocery",
                ),

                _category(
                  "Beauty",
                  Icons.face,
                  "beauty",
                ),

                _category(
                  "Books",
                  Icons.book,
                  "books",
                ),

                _category(
                  "Toys",
                  Icons.toys,
                  "toys",
                ),
              ],
            ),

            const SizedBox(height: 25),

            // 🛍 PRODUCTS
            Expanded(
              child: filteredProducts.isEmpty
                  ? const Center(
                child: Text(
                  "No products found",
                ),
              )
                  : ListView.builder(
                itemCount:
                filteredProducts.length,

                itemBuilder:
                    (context, index) {

                  final p =
                  filteredProducts[index];

                  return _productCard(p);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📂 CATEGORY CARD
  Widget _category(
      String title,
      IconData icon,
      String category,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CategoryPage(
                  category: category,
                ),
          ),
        );
      },

      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(
          vertical: 18,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
          BorderRadius.circular(16),

          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
            )
          ],
        ),

        child: Column(
          children: [

            Icon(
              icon,
              size: 35,
              color: const Color(0xFF6C63FF),
            ),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,

              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🛍 PRODUCT CARD
  Widget _productCard(dynamic product) {

    double amazon =
    product['amazon_price'];

    double flipkart =
    product['flipkart_price'];

    double meesho =
    product['meesho_price'];

    double bestPrice =
    [amazon, flipkart, meesho]
        .reduce((a, b) => a < b ? a : b);

    return Container(
      margin:
      const EdgeInsets.only(bottom: 15),

      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(18),

        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          )
        ],
      ),

      child: Column(
        children: [

          // 🔥 IMAGE + NAME
          Row(
            children: [

              ClipRRect(
                borderRadius:
                BorderRadius.circular(12),

                child: Image.network(
                  product['image'],

                  width: 85,
                  height: 85,

                  fit: BoxFit.cover,

                  errorBuilder:
                      (context, error, stackTrace) {

                    return Container(
                      width: 85,
                      height: 85,

                      color:
                      Colors.grey.shade300,

                      child: const Icon(
                        Icons.broken_image,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(
                      product['name'],

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "⭐ ${product['rating']}",
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 💰 PRICE ROW
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

            children: [

              _priceBox(
                "Amazon",
                amazon,
                bestPrice,
              ),

              _priceBox(
                "Flipkart",
                flipkart,
                bestPrice,
              ),

              _priceBox(
                "Meesho",
                meesho,
                bestPrice,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 💰 PRICE BOX
  Widget _priceBox(
      String platform,
      double price,
      double bestPrice,
      ) {

    bool isBest = price == bestPrice;

    String logoPath = "";

    if (platform == "Amazon") {
      logoPath = "assets/logos/amazon.jpg";
    }

    else if (platform == "Flipkart") {
      logoPath = "assets/logos/flipkart.jpg";
    }

    else if (platform == "Meesho") {
      logoPath = "assets/logos/meesho.png";
    }

    return Container(
      width: 90,

      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: isBest
            ? Colors.green.shade50
            : Colors.grey.shade100,

        borderRadius:
        BorderRadius.circular(12),

        border: Border.all(
          color: isBest
              ? Colors.green
              : Colors.grey.shade300,
        ),
      ),

      child: Column(
        children: [

          // 🔥 LOGO
          Image.asset(
            logoPath,

            height: 28,
            width: 28,

            fit: BoxFit.contain,

            errorBuilder:
                (context, error, stackTrace) {

              return const Icon(
                Icons.image_not_supported,
              );
            },
          ),

          const SizedBox(height: 6),

          Text(
            "₹$price",

            style: TextStyle(
              fontWeight: FontWeight.bold,

              color: isBest
                  ? Colors.green
                  : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}