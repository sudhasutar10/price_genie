import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SellerAddProductPage extends StatefulWidget {
  const SellerAddProductPage({super.key});

  @override
  State<SellerAddProductPage> createState() =>
      _SellerAddProductPageState();
}

class _SellerAddProductPageState
    extends State<SellerAddProductPage> {

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final categoryController = TextEditingController();

  List<Map<String, dynamic>> products = [];

  String sellerName = "";
  String shopName = "";

  @override
  void initState() {
    super.initState();
    loadSellerData();
    loadProducts();
  }

  /// 🔥 LOAD SELLER INFO
  Future<void> loadSellerData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      sellerName = prefs.getString("name") ?? "Seller";
      shopName = prefs.getString("shop") ?? "My Shop";
    });
  }

  /// 🔥 LOAD SAVED PRODUCTS
  Future<void> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString("seller_products");

    if (data != null) {
      setState(() {
        products =
        List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  /// 🔥 SAVE PRODUCTS
  Future<void> saveProducts() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      "seller_products",
      jsonEncode(products),
    );
  }

  /// 🔥 ADD PRODUCT
  void addProduct() async {
    String name = nameController.text.trim();
    String price = priceController.text.trim();
    String category = categoryController.text.trim();

    if (name.isEmpty ||
        price.isEmpty ||
        category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
        ),
      );
      return;
    }

    if (double.tryParse(price) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Price must be a number"),
        ),
      );
      return;
    }

    Map<String, dynamic> newProduct = {
      "name": name,
      "price": price,
      "category": category,
      "shop": shopName,
    };

    setState(() {
      products.add(newProduct);
    });

    await saveProducts();

    nameController.clear();
    priceController.clear();
    categoryController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Product Added Successfully"),
      ),
    );
  }

  /// 🔥 DELETE PRODUCT
  void deleteProduct(int index) async {
    setState(() {
      products.removeAt(index);
    });

    await saveProducts();
  }

  void logout() {
    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6C63FF),

      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        title: Text("Welcome, $sellerName 👋"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            /// SHOP NAME
            Text(
              shopName,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            /// FORM
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(15),
              ),
              child: Column(
                children: [

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Product Name",
                    ),
                  ),

                  TextField(
                    controller: priceController,
                    keyboardType:
                    TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Price",
                    ),
                  ),

                  TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: "Category",
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: addProduct,
                      child:
                      const Text("Add Product"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Your Products",
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            /// PRODUCT LIST
            Expanded(
              child: products.isEmpty
                  ? const Center(
                child: Text(
                  "No products added",
                  style: TextStyle(
                      color: Colors.white),
                ),
              )
                  : ListView.builder(
                itemCount: products.length,
                itemBuilder:
                    (context, index) {

                  final p = products[index];

                  return Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.shopping_bag,
                        color: Colors.deepPurple,
                      ),
                      title:
                      Text(p["name"]),
                      subtitle: Text(
                        "₹${p["price"]} • ${p["category"]}\n${p["shop"]}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          deleteProduct(index);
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
    );
  }
}