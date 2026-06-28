import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class CategoryPage extends StatefulWidget {
  final String? category;

  const CategoryPage({super.key, this.category});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {

  // ================= SORT =================

  String selectedSort = "Popularity";

  // ================= FILTERS =================

  Map<String, bool> filters = {

    // Electronics
    "Mobiles & Accessories": false,
    "Computers & Accessories": false,
    "Cameras & Photography": false,
    "Headphones": false,
    "Power Accessories": false,
    "Gaming": false,

    // Beauty
    "Skin Care": false,
    "Hair Care": false,
    "Makeup": false,

    // Grocery
    "Rice": false,
    "Snacks": false,
    "Beverages": false,

    // Books
    "Novels": false,
    "Comics": false,
    "Education": false,

    // Toys
    "Remote Cars": false,
    "Action Figures": false,
    "Puzzles": false,

    // Fashion
    "Men Wear": false,
    "Women Wear": false,
    "Shoes": false,
    "Watches": false,
    "Bags": false,
  };

  // ================= DROPDOWN STATES =================

  bool electronicsExpanded = true;
  bool beautyExpanded = true;
  bool groceryExpanded = true;
  bool booksExpanded = true;
  bool toysExpanded = true;
  bool fashionExpanded = true;

  // ================= PRODUCTS =================

  List products = [];
  bool isLoading = true;
  String error = "";

  // ================= CATEGORY LIST =================

  final List<Map<String, dynamic>> categories = [

    {
      "name": "fashion",
      "icon": Icons.checkroom,
      "color": Colors.pink,
    },

    {
      "name": "grocery",
      "icon": Icons.local_grocery_store,
      "color": Colors.green,
    },

    {
      "name": "beauty",
      "icon": Icons.face,
      "color": Colors.orange,
    },

    {
      "name": "electronics",
      "icon": Icons.devices,
      "color": Colors.blue,
    },

    {
      "name": "books",
      "icon": Icons.book,
      "color": Colors.purple,
    },

    {
      "name": "toys",
      "icon": Icons.toys,
      "color": Colors.red,
    },
  ];

  // ================= LOAD PRODUCTS =================

  Future<void> loadProducts() async {

    try {

      final response = await rootBundle.loadString(
        'assets/${widget.category}.json',
      );

      final data = json.decode(response);

      setState(() {

        products = data["products"] ?? [];
        isLoading = false;
      });

    } catch (e) {

      setState(() {

        error = "No data found for ${widget.category}";
        isLoading = false;
      });
    }
  }

  // ================= OPEN LINK =================

  Future<void> openBuyLink(String url) async {

    final Uri uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {

      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

    } else {

      debugPrint("Could not launch $url");
    }
  }

  @override
  void initState() {

    super.initState();

    if (widget.category != null) {

      loadProducts();

    } else {

      isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {

    // ================= CATEGORY GRID PAGE =================

    if (widget.category == null) {

      return Scaffold(

        backgroundColor: const Color(0xFFF5F6FA),

        appBar: AppBar(

          backgroundColor: const Color(0xFF6C63FF),

          title: const Text("Categories"),
        ),

        body: Padding(

          padding: const EdgeInsets.all(15),

          child: GridView.builder(

            itemCount: categories.length,

            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(

              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
            ),

            itemBuilder: (context, index) {

              final cat = categories[index];

              return GestureDetector(

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CategoryPage(
                        category: cat["name"],
                      ),
                    ),
                  );
                },

                child: Container(

                  decoration: BoxDecoration(

                    color: cat["color"].withOpacity(0.15),

                    borderRadius: BorderRadius.circular(22),
                  ),

                  child: Column(

                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [

                      CircleAvatar(

                        radius: 35,

                        backgroundColor:
                        cat["color"].withOpacity(0.2),

                        child: Icon(
                          cat["icon"],
                          size: 40,
                          color: cat["color"],
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(

                        cat["name"]
                            .toString()
                            .toUpperCase(),

                        style: TextStyle(

                          color: cat["color"],
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    // ================= PRODUCT PAGE =================

    return Scaffold(

      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(

        backgroundColor: const Color(0xFF6C63FF),

        title: Text(
          widget.category!.toUpperCase(),
        ),
      ),

      body: isLoading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : error.isNotEmpty

          ? Center(
        child: Text(
          error,
          style: const TextStyle(
            color: Colors.red,
          ),
        ),
      )

          : products.isEmpty

          ? const Center(
        child: Text("No products found"),
      )

          : Row(
        children: [

          // ================= FILTER SIDEBAR =================

          Container(

            width: 280,

            margin: const EdgeInsets.all(15),

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius:
              BorderRadius.circular(22),

              boxShadow: const [

                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                ),
              ],
            ),

            child: SingleChildScrollView(

              padding: const EdgeInsets.all(20),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Row(

                    children: [

                      Icon(
                        Icons.filter_alt_rounded,
                        color: Color(0xFF6C63FF),
                        size: 28,
                      ),

                      SizedBox(width: 10),

                      Text(

                        "Filters",

                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // ================= ELECTRONICS =================

                  if (widget.category == "electronics")

                    _modernDropdown(

                      title: "Electronics",

                      icon: Icons.devices,

                      color: Colors.blue,

                      expanded: electronicsExpanded,

                      onTap: () {

                        setState(() {

                          electronicsExpanded =
                          !electronicsExpanded;
                        });
                      },

                      children: [

                        "Mobiles & Accessories",
                        "Computers & Accessories",
                        "Cameras & Photography",
                        "Headphones",
                        "Power Accessories",
                        "Gaming",
                      ],
                    ),

                  // ================= BEAUTY =================

                  if (widget.category == "beauty")

                    _modernDropdown(

                      title: "Beauty",

                      icon: Icons.face,

                      color: Colors.orange,

                      expanded: beautyExpanded,

                      onTap: () {

                        setState(() {

                          beautyExpanded =
                          !beautyExpanded;
                        });
                      },

                      children: [

                        "Skin Care",
                        "Hair Care",
                        "Makeup",
                      ],
                    ),

                  // ================= GROCERY =================

                  if (widget.category == "grocery")

                    _modernDropdown(

                      title: "Grocery",

                      icon:
                      Icons.local_grocery_store,

                      color: Colors.green,

                      expanded: groceryExpanded,

                      onTap: () {

                        setState(() {

                          groceryExpanded =
                          !groceryExpanded;
                        });
                      },

                      children: [

                        "Rice",
                        "Snacks",
                        "Beverages",
                      ],
                    ),

                  // ================= BOOKS =================

                  if (widget.category == "books")

                    _modernDropdown(

                      title: "Books",

                      icon: Icons.book,

                      color: Colors.purple,

                      expanded: booksExpanded,

                      onTap: () {

                        setState(() {

                          booksExpanded =
                          !booksExpanded;
                        });
                      },

                      children: [

                        "Novels",
                        "Comics",
                        "Education",
                      ],
                    ),

                  // ================= TOYS =================

                  if (widget.category == "toys")

                    _modernDropdown(

                      title: "Toys",

                      icon: Icons.toys,

                      color: Colors.red,

                      expanded: toysExpanded,

                      onTap: () {

                        setState(() {

                          toysExpanded =
                          !toysExpanded;
                        });
                      },

                      children: [

                        "Remote Cars",
                        "Action Figures",
                        "Puzzles",
                      ],
                    ),

                  // ================= FASHION =================

                  if (widget.category == "fashion")

                    _modernDropdown(

                      title: "Fashion",

                      icon: Icons.checkroom,

                      color: Colors.pink,

                      expanded: fashionExpanded,

                      onTap: () {

                        setState(() {

                          fashionExpanded =
                          !fashionExpanded;
                        });
                      },

                      children: [

                        "Men Wear",
                        "Women Wear",
                        "Shoes",
                        "Watches",
                        "Bags",
                      ],
                    ),
                ],
              ),
            ),
          ),

          // ================= PRODUCT SECTION =================

          Expanded(

            child: Column(
              children: [

                // ================= SORT BAR =================

                Container(

                  margin: const EdgeInsets.only(
                    top: 15,
                    right: 15,
                  ),

                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                    BorderRadius.circular(18),

                    boxShadow: const [

                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 5,
                      ),
                    ],
                  ),

                  child: Row(

                    mainAxisAlignment:
                    MainAxisAlignment.end,

                    children: [

                      const Text(

                        "Sort By",

                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(width: 15),

                      DropdownButton<String>(

                        value: selectedSort,

                        underline:
                        const SizedBox(),

                        borderRadius:
                        BorderRadius.circular(15),

                        items: [

                          "Popularity",
                          "Price Low to High",
                          "Price High to Low",
                          "Newest",

                        ].map((e) {

                          return DropdownMenuItem(

                            value: e,
                            child: Text(e),
                          );

                        }).toList(),

                        onChanged: (value) {

                          setState(() {

                            selectedSort = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // ================= PRODUCT GRID =================

                Expanded(

                  child: GridView.builder(

                    padding:
                    const EdgeInsets.all(20),

                    itemCount: products.length,

                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(

                      crossAxisCount: 4,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.68,
                    ),

                    itemBuilder:
                        (context, index) {

                      final product =
                      products[index];

                      return buildProductCard(
                        product,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= PRODUCT CARD =================

  Widget buildProductCard(Map product) {

    double amazon =
    (product['amazon_price'] ?? 0)
        .toDouble();

    double flipkart =
    (product['flipkart_price'] ?? 0)
        .toDouble();

    double meesho =
    (product['meesho_price'] ?? 0)
        .toDouble();

    double bestPrice =
    [amazon, flipkart, meesho]
        .reduce((a, b) => a < b ? a : b);

    String bestPlatform;
    String bestLink;

    if (bestPrice == amazon) {

      bestPlatform = "Amazon";
      bestLink = product['amazon_link'] ?? "";

    } else if (bestPrice == flipkart) {

      bestPlatform = "Flipkart";
      bestLink = product['flipkart_link'] ?? "";

    } else {

      bestPlatform = "Meesho";
      bestLink = product['meesho_link'] ?? "";
    }

    return Container(

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
        BorderRadius.circular(18),

        boxShadow: const [

          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
          ),
        ],
      ),

      child: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          // IMAGE

          Expanded(

            flex: 5,

            child: ClipRRect(

              borderRadius:
              const BorderRadius.vertical(
                top: Radius.circular(18),
              ),

              child: Image.network(

                product['image'] ?? "",

                width: double.infinity,

                fit: BoxFit.cover,

                errorBuilder:
                    (
                    context,
                    error,
                    stackTrace,
                    ) {

                  return Container(

                    color:
                    Colors.grey.shade300,

                    child: const Center(

                      child: Icon(
                        Icons.broken_image,
                        size: 40,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // CONTENT

          Expanded(

            flex: 4,

            child: Padding(

              padding:
              const EdgeInsets.all(12),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(

                    product["name"] ?? "",

                    maxLines: 2,

                    overflow:
                    TextOverflow.ellipsis,

                    style: const TextStyle(

                      fontWeight:
                      FontWeight.bold,

                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [

                      const Icon(
                        Icons.star,
                        color: Colors.orange,
                        size: 18,
                      ),

                      const SizedBox(width: 5),

                      Text(
                        "${product['rating']}",
                      ),
                    ],
                  ),

                  const Spacer(),

                  Text(

                    "₹$bestPrice",

                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(

                    "Best on $bestPlatform",

                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(

                    width: double.infinity,

                    child: ElevatedButton(

                      onPressed: () {

                        openBuyLink(
                          bestLink,
                        );
                      },

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        const Color(
                          0xFF6C63FF,
                        ),

                        shape:
                        RoundedRectangleBorder(

                          borderRadius:
                          BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),

                      child: const Text(

                        "Buy Now",

                        style: TextStyle(
                          color: Colors.white,
                        ),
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

  // ================= MODERN DROPDOWN =================

  Widget _modernDropdown({

    required String title,
    required bool expanded,
    required VoidCallback onTap,
    required List<String> children,
    required IconData icon,
    required Color color,
  }) {

    return Container(

      margin: const EdgeInsets.only(
        bottom: 18,
      ),

      decoration: BoxDecoration(

        color: color.withOpacity(0.08),

        borderRadius:
        BorderRadius.circular(18),

        border: Border.all(
          color:
          color.withOpacity(0.25),
        ),
      ),

      child: Column(
        children: [

          InkWell(

            borderRadius:
            BorderRadius.circular(18),

            onTap: onTap,

            child: Padding(

              padding:
              const EdgeInsets.all(16),

              child: Row(
                children: [

                  CircleAvatar(

                    radius: 22,

                    backgroundColor:
                    color.withOpacity(0.15),

                    child: Icon(
                      icon,
                      color: color,
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(

                    child: Text(

                      title,

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),

                  AnimatedRotation(

                    duration:
                    const Duration(
                      milliseconds: 300,
                    ),

                    turns:
                    expanded ? 0.5 : 0,

                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: color,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (expanded)

            Padding(

              padding: const EdgeInsets.only(
                left: 10,
                right: 10,
                bottom: 12,
              ),

              child: Column(

                children:
                children.map((item) {

                  return Container(

                    margin:
                    const EdgeInsets.only(
                      bottom: 8,
                    ),

                    decoration: BoxDecoration(

                      color: Colors.white,

                      borderRadius:
                      BorderRadius.circular(
                        12,
                      ),
                    ),

                    child: CheckboxListTile(

                      value:
                      filters[item] ?? false,

                      activeColor: color,

                      checkboxShape:
                      RoundedRectangleBorder(

                        borderRadius:
                        BorderRadius.circular(
                          5,
                        ),
                      ),

                      controlAffinity:
                      ListTileControlAffinity
                          .leading,

                      title: Text(

                        item,

                        style:
                        const TextStyle(
                          fontSize: 14,
                          fontWeight:
                          FontWeight.w500,
                        ),
                      ),

                      onChanged: (value) {

                        setState(() {

                          filters[item] =
                          value!;
                        });
                      },
                    ),
                  );

                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}