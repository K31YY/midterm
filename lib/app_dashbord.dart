import 'package:flutter/material.dart';
import 'package:my_app/app_colors.dart';
import 'package:my_app/card/categories_screen.dart';
import 'package:my_app/card/contact_screen.dart';
import 'package:my_app/card/group_screen.dart';
import 'package:my_app/card/help_screen.dart';
import 'package:my_app/card/my_orders.dart';
import 'package:my_app/card/product_screen.dart';
import 'package:my_app/card/setting_screen.dart';
import 'package:my_app/card/top_news.dart';
import 'package:my_app/menu/favorite_items.dart';
import 'package:my_app/menu/navigation_menu.dart';
import 'package:my_app/menu/new_order.dart';
import 'package:my_app/menu/popular_items.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppDashbord extends StatefulWidget {
  const AppDashbord({super.key});

  @override
  State<AppDashbord> createState() => _AppDashbordState();
}

class _AppDashbordState extends State<AppDashbord> {
  String? fullname;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final sp = await SharedPreferences.getInstance();
    setState(() {
      fullname = sp.getString('FULLNAME');
    });
  }

  String greetingmsg() {
    String msg = '';
    var now = DateTime.now();
    int hour = now.hour;
    if (hour >= 12 && hour <= 16) {
      msg = 'Good Afternoon!';
    } else if (hour > 16 && hour <= 24) {
      msg = 'Good Evening!';
    } else {
      msg = 'Good Morning!';
    }
    return msg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('BBU STORE'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 1,
                child: ListTile(
                  leading: Icon(Icons.add_shopping_cart),
                  title: Text('New Order'),
                ),
              ),
              PopupMenuItem(
                value: 2,
                child: ListTile(
                  leading: Icon(Icons.share),
                  title: Text('Popular Items'),
                ),
              ),
              PopupMenuItem(
                value: 3,
                child: ListTile(
                  leading: Icon(Icons.favorite, color: AppColors.red),
                  title: Text('Favorite Items'),
                ),
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 1:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NewOrder()),
                  );
                  break;
                case 2:
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PopularItems(),
                    ),
                  );
                  break;
                case 3:
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FavoriteItems(),
                    ),
                  );
                  break;
              }
            },
          ),
        ],
      ),
      //===========================================
      drawer: const NavigationMenu(),
      //===========================================
      body: Container(
        color: AppColors.bgHome,
        child: Stack(
          children: <Widget>[
            // Background
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
            ),
            //===========================================
            //contents
            ListView(
              padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
              children: <Widget>[
                Container(
                  margin: EdgeInsets.only(bottom: 10),
                  height: 140,
                  child: Card(
                    child: Stack(
                      children: [
                        Container(
                          margin: EdgeInsets.all(10),
                          child: Text(
                            greetingmsg(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.bgColor,
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.fromLTRB(10, 36, 10, 10),
                          child: Text('$fullname'),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Row(
                            children: <Widget>[
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.bgColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6.0),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const MyOrders(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'My Orders'.toUpperCase(),
                                  style: TextStyle(color: AppColors.white),
                                ),
                              ),
                              SizedBox(width: 10),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const TopNews(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Top News'.toUpperCase(),
                                  style: TextStyle(color: AppColors.bgColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          bottom: 10,
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.bgColor,
                            child: Padding(
                              padding: EdgeInsets.all(3),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/user_profile.png',
                                  fit: BoxFit.cover,
                                ),
                              ), // Border width
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                //=========================================
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  children: <Widget>[
                    //card 1==============================
                    cardBox('Contacts', Icons.person),
                    //card 2==============================
                    cardBox('Groups', Icons.people),
                    //card 3==============================
                    cardBox('Products', Icons.shopping_cart),
                    //card 4==============================
                    cardBox('Categories', Icons.playlist_add_check),
                    //card 5==============================
                    cardBox('Help', Icons.question_mark),
                    //card 6==============================
                    cardBox('Setting', Icons.settings),
                  ],
                ),
                //=========================================
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget cardBox(String title, IconData icon) {
    return SizedBox(
      child: Card(
        //inkwell, InkResponse, GestureDetector
        child: InkWell(
          onTap: () {
            if (title == 'Contacts') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ContactScreen()),
              );
            } else if (title == 'Groups') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GroupScreen()),
              );
            } else if (title == 'Products') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProductScreen()),
              );
            } else if (title == 'Categories') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoriesScreen(),
                ),
              );
            } else if (title == 'Help') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HelpScreen()),
              );
            } else if (title == 'Setting') {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingScreen()),
              );
            }
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.bgColor,
                  borderRadius: BorderRadius.circular(180),
                ),
                child: Icon(icon, size: 55, color: AppColors.white),
              ),
              SizedBox(height: 10),
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: AppColors.bgColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
