import 'package:flutter/material.dart';
import '../data/dummy_products.dart';

class CompareScreen extends StatelessWidget {
  final String productId;

  const CompareScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final products = getProductsById(productId);
    final cheapest = getCheapestProduct(productId);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Comparison"),
      ),
      body: ListView(
        children: products.map((product) {
          bool isCheapest = product.price == cheapest.price;

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: Image.network(product.image),
              title: Text(product.title),
              subtitle: Text(
                "${product.platform}\nRating: ${product.rating}",
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "₹${product.price}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCheapest ? Colors.green : Colors.black,
                    ),
                  ),
                  if (isCheapest)
                    const Text(
                      "Best Price",
                      style: TextStyle(color: Colors.green, fontSize: 12),
                    )
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}