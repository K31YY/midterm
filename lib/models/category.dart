class Category {
  // fields
  String categoryId;
  String categoryName;
  String description;
  String image;
  // constructor
  Category({
    required this.categoryId,
    required this.categoryName,
    required this.description,
    required this.image,
  });
  //methods
  factory Category.fromJson(Map<String, dynamic> data) {
    return Category(
      categoryId: data['category_id'].toString(),
      categoryName: data['category_name'],
      description: data['description'],
      image: data['image'],
    );
  }
}