import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';

class GuestCustomDrawer extends StatefulWidget {
  const GuestCustomDrawer({super.key});

  @override
  State<GuestCustomDrawer> createState() => _GuestCustomDrawerState();
}

class _GuestCustomDrawerState extends State<GuestCustomDrawer> {
  String? _email;
  String _version = 'Unknown';

  final List<Map<String, dynamic>> menuItems = [
    {'type': 'menu', 'title': 'Sign Out', 'icon': 'assets/images/signout.png'},
  ];

  @override
  void initState() {
    super.initState();
    // _loadUserData();
    _initPackageInfo();
  }

  // Future<void> _loadUserData() async {
  //   try {
  //     final email = await StorageServices.getEmail();
  //     if (mounted) {
  //       setState(() {
  //         _email = email;
  //       });
  //     }
  //   } catch (e) {
  //     debugPrint('Error loading user data in drawer: $e');
  //   }
  // }

  Future<void> _initPackageInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();

    setState(() {
      _version = '${packageInfo.version}+${packageInfo.buildNumber}';
    });
  }

  List<Widget> buildMenuTiles(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    List<Widget> tiles = [];

    for (var item in menuItems) {
      if (item['type'] == 'menu') {
        tiles.add(
          ListTile(
            dense: true,
            leading: Image.asset(
              item['icon'],
              color: CustomColors.blackColor,
            ),
            title: Text(
              item['title'],
              style: TextStyle(
                color: CustomColors.blackColor,
                fontSize: 14 * textScaleFactor,
              ),
            ),
            onTap: () {
              if (item['title'] == 'Sign Out') {
                _showSignOutDialog(context);
              } else {
                Navigator.pop(context);
              }
            },
          ),
        );
      }
    }

    // Add the Divider and version number as a ListTile
    tiles.add(
      const Divider(
        color: Colors.grey,
        thickness: 1,
      ),
    );
    tiles.add(
      ListTile(
        dense: true,
        title: Text(
          'Version: $_version',
          style: TextStyle(
            color: CustomColors.blackColor,
            fontSize: 14 * textScaleFactor,
          ),
        ),
        // onTap: () {},
      ),
    );

    return tiles;
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Are you sure you want to sign out?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                side:
                    const BorderSide(color: CustomColors.goldenColor, width: 2),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.black),
              ),
            ),
            TextButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                    CustomColors.goldenColor.withOpacity(0.5)),
                shape: WidgetStateProperty.all(RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15))),
              ),
              onPressed: () async {
                await Constants.logout(context);
              },
              child: const Text(
                'Sure',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Drawer(
      backgroundColor: CustomColors.backgroundColor,
      child: ListView(
        children: <Widget>[
          Container(
            height: screenWidth * 1.5,
            decoration: const BoxDecoration(
              color: CustomColors.backgroundColor,
            ),
            child: DrawerHeader(
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: CircleAvatar(
                              radius: screenWidth * 0.08,
                              backgroundColor: CustomColors.goldenColor,
                              child: Icon(
                                Icons.person,
                                color: Colors.white,
                                size: screenWidth * 0.1,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Hey, Guest",
                                style: TextStyle(
                                  color: CustomColors.blackColor,
                                  fontSize: textScaleFactor * 20,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (_email != null) ...[
                                const SizedBox(height: 4),
                                // Text(
                                //   "Guest",
                                //   style: TextStyle(
                                //     color: CustomColors.blackColor,
                                //     fontSize: textScaleFactor * 18,
                                //     fontWeight: FontWeight.w500,
                                //   ),
                                // ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...buildMenuTiles(context),
        ],
      ),
    );
  }
}
