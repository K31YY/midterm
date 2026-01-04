import 'dart:convert';
import 'dart:io';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/app_url.dart';
import 'package:my_app/models/product.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final _keyForm = GlobalKey<FormState>();
  File? _image;
  late Future<List<Product>> _products;

  @override
  // Initialize state
  void initState() {
    super.initState();
    _products = getProduct();
  }

  // Function to refresh the categories list
  void refresh() {
    setState(() {
      _products = getProduct();
    });
  }

  // Function to pick image from gallery or camera
  Future<void> _pickImage() async {
    final imgPicker = ImagePicker();
    final image = await imgPicker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _image = File(image.path);
      });
    }
  }

  // Function to add a new product
  Future<void> addProduct(
    String name,
    String desc,
    String category,
    String qty,
    String price,
    String status,
    File? image,
  ) async {
    EasyLoading.show();
    await Future.delayed(const Duration(seconds: 1));
    var uri = Uri.parse('http://10.0.2.2/midtermdb/products/add_product.php');
    var request = http.MultipartRequest('POST', uri);

    request.fields['name_new'] = name;
    request.fields['category_new'] = category;
    request.fields['desc_new'] = desc;
    request.fields['qty_new'] = qty;
    request.fields['price_new'] = price;
    request.fields['status_new'] = status;
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    var response = await request.send();
    if (response.statusCode == 200) {
      final res = await http.Response.fromStream(response);
      final msg = jsonDecode(res.body);
      if (msg['success'] == 1) {
        EasyLoading.showSuccess("${msg['msg_success']}");
        if (!mounted) return;
        Navigator.pop(context);
        _image = null;
      } else {
        EasyLoading.showError("${msg['msg_error']}");
      }
    } else {
      EasyLoading.showError('Failed to add product');
    }
  }

  // Function to get a product
  Future<List<Product>> getProduct() async {
    var url = Uri.parse('${AppUrl.prourl}products/get_product.php');
    var response = await http.get(url);

    List list = jsonDecode(response.body);
    return list.map((data) => Product.fromJson(data)).toList();
  }

  // Function to delete a product
  // Future<void> deleteProduct(String id, String imageName) async {
  //   EasyLoading.show();
  //   await Future.delayed(Duration(seconds: 1));
  //   var url = Uri.parse('${AppUrl.url1}products/delete_product.php');
  //   var response = await http.post(
  //     url,
  //     body: {'product_id': id, 'image_name': imageName},
  //   );
  //   if (response.statusCode == 200) {
  //     final msg = jsonDecode(response.body);
  //     if (msg['success'] == 1) {
  //       EasyLoading.showSuccess("${msg['msg_success']}");
  //       refresh();
  //     } else {
  //       EasyLoading.showError("${msg['msg_error']}");
  //     }
  //   } else {
  //     EasyLoading.showError('Failed to send request to server');
  //   }
  // }

  // Function to delete a product with confirmation dialog
  // Future<void> confirmDelete(String id, String name, String imageName) async {
  //   final isDeleted = await showDialog<bool>(
  //     context: context,
  //     builder: (BuildContext dialogContext) {
  //       return AlertDialog(
  //         title: Text('Confirm Delete'),
  //         content: Text("Are you sure you want to delete product: '$name'?"),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(dialogContext).pop(false),
  //             child: Text('NO'),
  //           ),
  //           TextButton(
  //             onPressed: () => Navigator.of(dialogContext).pop(true),
  //             child: Text('YES'),
  //           ),
  //         ],
  //       );
  //     },
  //   );

  //   if (isDeleted == true) {
  //     deleteProduct(id, imageName);
  //   }
  // }

  //Update Product Dialog
  Future<void> _updateProduct(
    String id,
    String name,
    String desc,
    String category,
    String qty,
    String price,
    String status,
    File? image,
  ) async {
    // Implementation for updating product
    EasyLoading.show();
    await Future.delayed(Duration(seconds: 1));
    var uri = Uri.parse('${AppUrl.prourl}products/update_product.php');
    var request = http.MultipartRequest('POST', uri);

    request.fields['id_update'] = id;
    request.fields['name_update'] = name;
    request.fields['desc_update'] = desc;
    request.fields['category_update'] = category;
    request.fields['qty_update'] = qty;
    request.fields['price_update'] = price;
    request.fields['status_update'] = status;
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }
    var response = await request.send();
    if (response.statusCode == 200) {
      final res = await http.Response.fromStream(response);
      final msg = jsonDecode(res.body);
      if (msg['success'] == 1) {
        EasyLoading.showSuccess("${msg['msg_success']}");
        if (!mounted) return;
        Navigator.pop(context);
      } else {
        EasyLoading.showError("${msg['msg_error']}");
      }
    } else {
      EasyLoading.showError('Failed to send request to server');
    }
  }

  // Function to show add product dialog
  void _addProductDialog(BuildContext context) {
    final namecontroller = TextEditingController();
    final categorycontroller = TextEditingController();
    final desccontroller = TextEditingController();
    final qtycontroller = TextEditingController();
    final pricecontroller = TextEditingController();
    final statuscontroller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Form(
            key: _keyForm,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "New Product",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => _pickImage(),
                    child:
                        // condition ? EXPR1 :  EXPR2
                        _image == null
                        ? Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              size: 50,
                              color: Colors.grey,
                            ),
                          )
                        : Image.file(_image!, height: 150, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter product name';
                      }
                      return null;
                    },
                    controller: namecontroller,
                    decoration: InputDecoration(
                      labelText: "Product Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter category name';
                      }
                      return null;
                    },
                    controller: categorycontroller,
                    decoration: InputDecoration(
                      labelText: "Category Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: desccontroller,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Description",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter product quentity';
                      }
                      return null;
                    },
                    controller: qtycontroller,
                    decoration: InputDecoration(
                      labelText: "Quentity",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter product price';
                      }
                      return null;
                    },
                    controller: pricecontroller,
                    decoration: InputDecoration(
                      labelText: "Price",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: statuscontroller,
                    decoration: InputDecoration(
                      labelText: "Status",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_keyForm.currentState!.validate()) {
                        String name = namecontroller.text;
                        String category = categorycontroller.text;
                        String desc = desccontroller.text;
                        String qty = qtycontroller.text;
                        String price = pricecontroller.text;
                        String status = statuscontroller.text;
                        addProduct(
                          name,
                          desc,
                          category,
                          qty,
                          price,
                          status,
                          _image,
                        ).then((_) => refresh());
                      }
                      // Handle save action
                    },
                    icon: Icon(Icons.add, color: AppColors.white),
                    label: Text(
                      "Add Product",
                      style: TextStyle(color: AppColors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 55),
                      backgroundColor: AppColors.bgColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _updateProductDialog(BuildContext context, Product product) {
    final namecontroller = TextEditingController(text: product.name);
    final categorycontroller = TextEditingController(text: product.category);
    final desccontroller = TextEditingController(text: product.description);
    final qtycontroller = TextEditingController(text: product.qty);
    final pricecontroller = TextEditingController(text: product.price);
    final statuscontroller = TextEditingController(text: product.status);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Form(
            key: _keyForm,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Update Product",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => _pickImage(),
                    child:
                        // condition ? EXPR1 :  EXPR2
                        _image == null
                        ? Container(
                            height: 150,
                            //width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.network(
                              '${AppUrl.proimgUrl}${product.image}',
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.file(_image!, height: 150, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter product name';
                      }
                      return null;
                    },
                    controller: namecontroller,
                    decoration: InputDecoration(
                      labelText: "Product Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter category name';
                      }
                      return null;
                    },
                    controller: categorycontroller,
                    decoration: InputDecoration(
                      labelText: "Category Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: desccontroller,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Description",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter product quentity';
                      }
                      return null;
                    },
                    controller: qtycontroller,
                    decoration: InputDecoration(
                      labelText: "Quentity",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter product price';
                      }
                      return null;
                    },
                    controller: pricecontroller,
                    decoration: InputDecoration(
                      labelText: "Price",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: statuscontroller,
                    decoration: InputDecoration(
                      labelText: "Status",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_keyForm.currentState!.validate()) {
                        String name = namecontroller.text;
                        String category = categorycontroller.text;
                        String desc = desccontroller.text;
                        String qty = qtycontroller.text;
                        String price = pricecontroller.text;
                        String status = statuscontroller.text;
                        _updateProduct(
                          product.productId,
                          name,
                          desc,
                          category,
                          qty,
                          price,
                          status,
                          _image,
                        ).then((_) => refresh());
                      }
                      // Handle save action
                    },
                    icon: Icon(Icons.edit, color: AppColors.white),
                    label: Text(
                      "Update Product",
                      style: TextStyle(color: AppColors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 55),
                      backgroundColor: AppColors.bgColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Products'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_rounded),
            onPressed: () => _addProductDialog(context),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _products,
        builder: (context, data) {
          if (!data.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          // Extract products list
          final product = data.data;
          if (product == null || product.isEmpty) {
            return Center(child: Text('No products...'));
          }
          return ListView.builder(
            itemCount: product.length,
            itemBuilder: (context, index) {
              final currentProduct = product[index];
              return Card(
                child: ListTile(
                  leading: Image.network(
                    '${AppUrl.proimgUrl}${currentProduct.image}',
                    width: 100,
                    height: 170,
                    // fit: BoxFit.cover,
                  ),
                  title: Text(currentProduct.name),
                  subtitle: Text(currentProduct.description),
                  trailing: PopupMenuButton<int>(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 1,
                        child: ListTile(
                          leading: Icon(Icons.edit, color: AppColors.bgColor),
                          title: Text('Edit'),
                        ),
                      ),
                      // PopupMenuItem(
                      //   value: 2,
                      //   child: ListTile(
                      //     leading: Icon(Icons.delete, color: AppColors.red),
                      //     title: Text('Delete'),
                      //   ),
                      // ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 1:
                          _image = null;
                          _updateProductDialog(context, currentProduct);
                          break;
                        case 2:
                          // confirmDelete(
                          //   currentProduct.productId,
                          //   currentProduct.productName,
                          //   currentProduct.image,
                          // );
                          break;
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
