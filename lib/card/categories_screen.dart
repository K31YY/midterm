import 'dart:convert';
import 'dart:io';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/app_url.dart';
import 'package:my_app/models/category.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _keyForm = GlobalKey<FormState>();
  File? _image;
  late Future<List<Category>> _categories;

  @override
  // Initialize state
  void initState() {
    super.initState();
    _categories = getCategories();
  }

  // Function to refresh the categories list
  void refresh() {
    setState(() {
      _categories = getCategories();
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

  // Function to add a new category
  Future<void> addCategory(String name, String desc, File? image) async {
    EasyLoading.show();
    await Future.delayed(const Duration(seconds: 1));
    var uri = Uri.parse(
      'http://172.20.10.5/years4/categories/add_category.php',
    );
    var request = http.MultipartRequest('POST', uri);

    request.fields['category_name_new'] = name;
    request.fields['desc_new'] = desc;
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
      EasyLoading.showError('Failed to add category');
    }
  }

  // Function to get a category
  Future<List<Category>> getCategories() async {
    var url = Uri.parse('${AppUrl.url}categories/get_categories.php');
    var response = await http.get(url);

    List list = jsonDecode(response.body);
    return list.map((data) => Category.fromJson(data)).toList();
  }

  // Function to delete a category
  Future<void> deleteCategory(String id, String imageNmae) async {
    EasyLoading.show();
    await Future.delayed(Duration(seconds: 1));
    var url = Uri.parse('${AppUrl.url}categories/delete_category.php');
    var response = await http.post(
      url,
      body: {'category_id': id, 'image_name': imageNmae},
    );
    if (response.statusCode == 200) {
      final msg = jsonDecode(response.body);
      if (msg['success'] == 1) {
        EasyLoading.showSuccess("${msg['msg_success']}");
        refresh();
      } else {
        EasyLoading.showError("${msg['msg_error']}");
      }
    } else {
      EasyLoading.showError('Failed to send request to server');
    }
  }

  // Function to delete a contact with confirmation dialog
  Future<void> confirmDelete(String id, String name, String imageNmae) async {
    final isDeleted = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Confirm Delete'),
          content: Text(
            "Are you sure you want to delete category name: '$name'?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('NO'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('YES'),
            ),
          ],
        );
      },
    );

    if (isDeleted == true) {
      deleteCategory(id, imageNmae);
    }
  }

  //Update Category Dialog
  Future<void> _updateCategory(
    String id,
    String name,
    String desc,
    File? image,
  ) async {
    // Implementation for updating category
    EasyLoading.show();
    await Future.delayed(Duration(seconds: 1));
    var uri = Uri.parse('${AppUrl.url}categories/update_category.php');
    var request = http.MultipartRequest('POST', uri);

    request.fields['id_update'] = id;
    request.fields['name_update'] = name;
    request.fields['desc_update'] = desc;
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

  // Function to show add category dialog
  void _addCategoryDialog(BuildContext context) {
    final namecontroller = TextEditingController();
    final desccontroller = TextEditingController();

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
                    "New Category",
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
                        return 'Please enter category name';
                      }
                      return null;
                    },
                    controller: namecontroller,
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
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_keyForm.currentState!.validate()) {
                        String name = namecontroller.text;
                        String desc = desccontroller.text;
                        addCategory(name, desc, _image).then((_) => refresh());
                      }
                      // Handle save action
                    },
                    icon: Icon(Icons.add, color: AppColors.white),
                    label: Text(
                      "Add Category",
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

  void _updateCategoryDialog(BuildContext context, Category category) {
    final namecontroller = TextEditingController(text: category.categoryName);
    final desccontroller = TextEditingController(text: category.description);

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
                    "Update Category",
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
                              '${AppUrl.imgUrl}${category.image}',
                              //height: 150,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.file(_image!, height: 150, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter category name';
                      }
                      return null;
                    },
                    controller: namecontroller,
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
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_keyForm.currentState!.validate()) {
                        String name = namecontroller.text;
                        String desc = desccontroller.text;
                        _updateCategory(
                          category.categoryId,
                          name,
                          desc,
                          _image,
                        ).then((_) => refresh());
                      }
                      // Handle save action
                    },
                    icon: Icon(Icons.edit, color: AppColors.white),
                    label: Text(
                      "Update Category",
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
        title: Text('Categories'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_rounded),
            onPressed: () => _addCategoryDialog(context),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _categories,
        builder: (context, data) {
          if (!data.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          // Extract categories list
          final categories = data.data;
          if (categories == null || categories.isEmpty) {
            return Center(child: Text('No categories.'));
          }
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                child: ListTile(
                  leading: Image.network(
                    '${AppUrl.imgUrl}${category.image}',
                    width: 100,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                  title: Text(category.categoryName),
                  subtitle: Text(category.description),
                  trailing: PopupMenuButton<int>(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 1,
                        child: ListTile(
                          leading: Icon(Icons.edit, color: AppColors.bgColor),
                          title: Text('Update'),
                        ),
                      ),
                      PopupMenuItem(
                        value: 2,
                        child: ListTile(
                          leading: Icon(Icons.delete, color: AppColors.red),
                          title: Text('Delete'),
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 1:
                          _image = null;
                          _updateCategoryDialog(context, category);
                          break;
                        case 2:
                          confirmDelete(
                            category.categoryId,
                            category.categoryName,
                            category.image,
                          );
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
