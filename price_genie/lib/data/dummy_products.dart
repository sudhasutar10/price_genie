class Product {
  final String id;
  final String title;
  final double price;
  final double rating;
  final String image;
  final String platform;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.rating,
    required this.image,
    required this.platform,
  });
}

List<Product> dummyProducts = [
  // iPhone 14
  Product(
    id: "1",
    title: "iPhone 14 (128GB)",
    price: 69999,
    rating: 4.5,
    image: "https://via.placeholder.com/150",
    platform: "Flipkart",
  ),
  Product(
    id: "1",
    title: "iPhone 14 (128GB)",
    price: 71999,
    rating: 4.6,
    image: "https://via.placeholder.com/150",
    platform: "Amazon",
  ),

  // Samsung S23
  Product(
    id: "2",
    title: "Samsung Galaxy S23",
    price: 54999,
    rating: 4.4,
    image: "https://via.placeholder.com/150",
    platform: "Flipkart",
  ),
  Product(
    id: "2",
    title: "Samsung Galaxy S23",
    price: 55999,
    rating: 4.5,
    image: "https://via.placeholder.com/150",
    platform: "Amazon",
  ),

  // Shoes
  Product(
    id: "3",
    title: "Nike Running Shoes",
    price: 2999,
    rating: 4.2,
    image: "https://via.placeholder.com/150",
    platform: "Flipkart",
  ),
  Product(
    id: "3",
    title: "Nike Running Shoes",
    price: 3199,
    rating: 4.3,
    image: "https://via.placeholder.com/150",
    platform: "Amazon",
  ),
];

List<Product> getProductsById(String id) {
  return dummyProducts.where((p) => p.id == id).toList();
}

Product getCheapestProduct(String id) {
  List<Product> products = getProductsById(id);
  products.sort((a, b) => a.price.compareTo(b.price));
  return products.first;
}