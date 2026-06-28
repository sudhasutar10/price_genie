import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStoresPage extends StatefulWidget {
  const LocalStoresPage({super.key});

  @override
  State<LocalStoresPage> createState() =>
      _LocalStoresPageState();
}

class _LocalStoresPageState
    extends State<LocalStoresPage> {

  List<Map<String, dynamic>> sellerProducts = [];

  @override
  void initState() {
    super.initState();
    loadSellerProducts();
  }

  /// 🔥 LOAD PRODUCTS
  Future<void> loadSellerProducts() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString("seller_products");

    if (data != null) {
      setState(() {
        sellerProducts =
        List<Map<String, dynamic>>.from(
          jsonDecode(data),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        title: const Text(
          "Local Stores",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            /// 🔍 SEARCH BAR
            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                  )
                ],
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText:
                  "Search products...",
                  border: InputBorder.none,
                  icon: Icon(Icons.search),
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// 🔥 HEADER
            const Text(
              "Products From Local Sellers",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            /// 🔥 PRODUCT LIST
            Expanded(
              child: sellerProducts.isEmpty
                  ? const Center(
                child: Text(
                  "No products added yet",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
              )

                  : ListView.builder(
                itemCount:
                sellerProducts.length,

                itemBuilder:
                    (context, index) {

                  final product =
                  sellerProducts[index];

                  return Container(
                    margin:
                    const EdgeInsets.only(
                        bottom: 20),

                    padding:
                    const EdgeInsets.all(
                        18),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                      BorderRadius
                          .circular(20),

                      boxShadow: const [
                        BoxShadow(
                          color:
                          Colors.black12,
                          blurRadius: 6,
                        ),
                      ],
                    ),

                    child: Row(
                      children: [

                        /// 🔥 PRODUCT ICON
                        Container(
                          width: 70,
                          height: 70,

                          decoration:
                          BoxDecoration(
                            color: const Color(
                                0xFF6C63FF)
                                .withOpacity(
                                0.1),

                            borderRadius:
                            BorderRadius
                                .circular(
                                15),
                          ),

                          child: const Icon(
                            Icons.shopping_bag,
                            color:
                            Color(0xFF6C63FF),
                            size: 35,
                          ),
                        ),

                        const SizedBox(
                            width: 18),

                        /// 🔥 DETAILS
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                            children: [

                              Text(
                                product["name"],
                                style:
                                const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),

                              const SizedBox(
                                  height: 6),

                              Text(
                                "Category: ${product["category"]}",
                                style:
                                const TextStyle(
                                  color:
                                  Colors.grey,
                                ),
                              ),

                              const SizedBox(
                                  height: 6),

                              Text(
                                "Store: ${product["shop"]}",
                                style:
                                const TextStyle(
                                  color:
                                  Colors.blue,
                                  fontWeight:
                                  FontWeight
                                      .w500,
                                ),
                              ),

                              const SizedBox(
                                  height: 8),

                              Text(
                                "₹${product["price"]}",
                                style:
                                const TextStyle(
                                  color:
                                  Colors.green,
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// 🔥 BUTTON
                        ElevatedButton(
                          onPressed: () {},

                          style:
                          ElevatedButton
                              .styleFrom(
                            backgroundColor:
                            const Color(
                                0xFF6C63FF),

                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),

                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius
                                  .circular(
                                  12),
                            ),
                          ),

                          child: const Text(
                            "Buy",
                            style: TextStyle(
                              color:
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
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