import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/services/storage_services.dart';
import 'package:unomiru/views/widgets/customhome_tabbar.dart';
import 'package:unomiru/views/widgets/custom_drawer_widget.dart';
import 'package:unomiru/views/widgets/menuicon_menu_widget.dart';
import 'hospitality.dart';
import 'opportunity_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final int _selectedIndex = 0;
  int _selectedTabIndex = 0;
  String searchQuery = '';
  bool _isSearchActive = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ValueNotifier<Color> _menuIconColor =
      ValueNotifier<Color>(Colors.white);
  String? _username;
  String? _email;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _menuIconColor.value = Colors.white;
  }

  final List<Map<String, dynamic>> gridItems = [
    {
      'title': 'Hospitality',
      'subtitle': 'Hotel | Restaurant | Cafe',
      'description':
          'Explore the best in hospitality with our top recommendations for hotels, restaurants, and cafes.',
      'image': 'assets/homepage/hospital.png',
      'route': const Hospitaliy(),
    },
    {
      'title': 'Events',
      'subtitle': 'Hotel | Restaurant | Cafe',
      'description': 'Discover upcoming events.',
      'image': 'assets/homepage/events.png',
    },
    {
      'title': 'Education',
      'subtitle': 'Kids | Schools | University',
      'description':
          'Find the best educational resources for kids, schools, and universities.',
      'image': 'assets/homepage/education.png'
    },
    {
      'title': 'Wellbeing',
      'subtitle': 'Wellness | Parenting | LifeStyle',
      'description':
          'Enhance your lifestyle with our wellness and parenting tips.',
      'image': 'assets/homepage/wellbeing.png'
    },
    {
      'title': 'Real Estate',
      'subtitle': 'Residential | Commercial | Luxury',
      'description':
          'Explore residential, commercial, and luxury real estate opportunities.',
      'image': 'assets/homepage/real_estate.png'
    },
    {
      'title': 'Upskilling',
      'subtitle': 'Workshops | Certifications | E-Learning',
      'description':
          'Advance your career with workshops, certifications, and e-learning resources.',
      'image': 'assets/homepage/upskilling.png'
    },
    {
      'title': 'Careers',
      'subtitle': 'Job Fairs | Interviews | Networking',
      'description':
          'Find career opportunities, job fairs, and networking events.',
      'image': 'assets/homepage/career.png'
    },
    {
      'title': 'Business',
      'subtitle': 'Opportunity | Sales | Client Engagement',
      'description':
          'Discover business opportunities, sales strategies, and client engagement tips.',
      'image': 'assets/homepage/business.png',
      'route': const OpportunityScreen(),
    },
    {
      'title': 'Explore',
      'subtitle': 'Travel | Adventure | Culture',
      'description':
          'Embark on adventures and explore different cultures around the world.',
      'image': 'assets/homepage/explore.png',
    },
    {
      'title': 'UnoBuddy',
      'subtitle': 'Get in Touch',
      'description': 'Connect with UnoBuddy for assistance and support.',
      'image': 'assets/homepage/uno.png'
    },
  ];

  List<Map<String, dynamic>> getFilteredItems() {
    if (searchQuery.isEmpty) return gridItems;

    return gridItems.where((item) {
      final title = item['title'].toString().toLowerCase();
      final searchLower = searchQuery.toLowerCase();
      return title.contains(searchLower);
    }).toList();
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
  }

  Future<void> _loadUserData() async {
    try {
      final username = await StorageServices.getUsername();
      final email = await StorageServices.getEmail();

      if (mounted) {
        setState(() {
          _username = username;
          _email = email;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _username = null;
          _email = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building HomeScreen - Username: $_username, Email: $_email');
    final filteredItems = getFilteredItems();
    return Scaffold(
      key: _scaffoldKey,
      body: _selectedIndex == 0
          ? SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    height: 320,
                    child: Stack(
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                "assets/background.png",
                              ),
                              fit: BoxFit.fill,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 45),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 5.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomMenuIcon(
                                        scaffoldKey: _scaffoldKey,
                                        colorNotifier: _menuIconColor),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 50,
                                          child: _isSearchActive
                                              ? TextField(
                                                  onChanged: (value) {
                                                    setState(() {
                                                      searchQuery = value;
                                                    });
                                                  },
                                                  style: const TextStyle(
                                                      color: Colors.white),
                                                  decoration:
                                                      const InputDecoration(
                                                    hintText: "Search",
                                                    hintStyle: TextStyle(
                                                        color: Colors.white),
                                                    border:
                                                        UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Colors.white),
                                                    ),
                                                    focusedBorder:
                                                        UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .transparent),
                                                    ),
                                                    enabledBorder:
                                                        UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .transparent),
                                                    ),
                                                    disabledBorder:
                                                        UnderlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: Colors
                                                              .transparent),
                                                    ),
                                                  ),
                                                  cursorColor: Colors.white,
                                                )
                                              : GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      _isSearchActive = true;
                                                    });
                                                  },
                                                  child: const Icon(
                                                    Icons.search,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                        ),
                                        if (_isSearchActive)
                                          IconButton(
                                            icon: const Icon(Icons.close,
                                                color: Colors.white),
                                            onPressed: () {
                                              setState(() {
                                                _isSearchActive = false;
                                                searchQuery = '';
                                              });
                                            },
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 40),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Image.asset(
                                    'assets/app_logo.png',
                                    height: 70,
                                    width: 70,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              RichText(
                                text: const TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "Experience Tomorrow",
                                      style: TextStyle(
                                          color: CustomColors.homebanner,
                                          fontSize: 28,
                                          fontFamily: "Montaga"),
                                    ),
                                    TextSpan(
                                      text: "\n ",
                                      style: TextStyle(
                                          color: CustomColors.homebanner,
                                          fontSize: 28,
                                          fontFamily: "Montaga"),
                                    ),
                                    TextSpan(
                                      text: "with UnoMiru Today.",
                                      style: TextStyle(
                                          color: CustomColors.homebanner,
                                          fontSize: 28,
                                          fontFamily: "Montaga"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  HomeGrid(
                    selectedTabIndex: _selectedTabIndex,
                    gridItems: filteredItems,
                    onTabChanged: _onTabChanged,
                  ),
                ],
              ),
            )
          : Container(
              height: double.infinity,
              width: double.infinity,
              color: CustomColors.background,
              alignment: Alignment.center,
              padding: const EdgeInsets.only(left: 25, right: 25),
              child: const Text(
                "New Features and Updates, Coming Shortly",
                style: TextStyle(
                  fontSize: 25,
                  color: CustomColors.blackColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
      drawer: const CustomDrawer(),
    );
  }
}

class HomeGrid extends StatelessWidget {
  final int selectedTabIndex;
  final List<Map<String, dynamic>> gridItems;
  final ValueChanged<int> onTabChanged;

  const HomeGrid({
    super.key,
    required this.selectedTabIndex,
    required this.gridItems,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CustomColors.appBeigeColor.withOpacity(0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTabBar(onTabChanged: onTabChanged),
          const SizedBox(height: 10),
          if (selectedTabIndex == 0) ...[
            const Center(
              child: Text(
                'Transforming Industries with\n Immersive VR360 Experiences.',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  color: CustomColors.fontColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 10),
          ],
          selectedTabIndex == 0
              ? Padding(
                  padding:
                      const EdgeInsets.only(left: 20.0, right: 20, bottom: 20),
                  child: GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: gridItems.length,
                    itemBuilder: (context, index) {
                      final item = gridItems[index];
                      return GestureDetector(
                        onTap: () => _showItemDetails(context, item),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFEBE3D8),
                                Color(0xFFF8F3ED),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                spreadRadius: 0.5,
                                blurRadius: 5,
                                offset: const Offset(0, 13),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                item['image'],
                                width: 79,
                                height: 79,
                                fit: BoxFit.cover,
                              ),
                              Text(
                                item['title'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item['subtitle'],
                                style: const TextStyle(
                                  fontSize: 7,
                                  color: CustomColors.blackColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              : Container(
                  height: 500,
                  color: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 50),
                  child: const Center(
                    child: Text(
                      'Coming Soon . . .',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: CustomColors.fontColor,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  void _showItemDetails(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: CustomColors.appBeigeColor,
          shadowColor: Colors.black,
          title: Text(item['title'],
              style: const TextStyle(color: CustomColors.blackColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item['subtitle'],
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(item['description']),
            ],
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                side:
                    const BorderSide(color: CustomColors.goldenColor, width: 2),
              ),
              child: const Text(
                'Close',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            if (item['route'] != null)
              TextButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                      CustomColors.goldenColor.withOpacity(0.5)),
                  shape: WidgetStateProperty.all(RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15))),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => item['route']),
                  );
                },
                child: const Text(
                  'Open',
                  style: TextStyle(color: Colors.black),
                ),
              ),
          ],
        );
      },
    );
  }
}
