class Product {
  // fields
  String productId;
  String name;
  String category;
  String description;
  String qty;
  String price;
  String image;
  String status;

  // constructor
  Product({
    required this.productId,
    required this.name,
    required this.category,
    required this.description,
    required this.qty,
    required this.price,
    required this.image,
    required this.status,
  });

  //methods
  factory Product.fromJson(Map<String, dynamic> data) {
    return Product(
      productId: data['product_id'].toString(),
      name: data['name'],
      category: data['category'],
      qty: data['qty'].toString(),
      price: data['price'].toString(),
      description: data['description'],
      image: data['image'],
      status: data['status'].toString(),
    );
  }
}
