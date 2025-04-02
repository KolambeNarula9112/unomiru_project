import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/models/property_model.dart';
import 'package:unomiru/services/guest_service.dart';
import 'package:unomiru/services/search_api_service.dart';
import 'package:unomiru/views/screen/viewer_screen.dart';
import 'package:unomiru/views/widgets/custom_navbar.dart';
import 'package:unomiru/views/widgets/guest_customdrawer.dart';
import '../../models/guest_model.dart';
import 'started_screen.dart';

class GuestPage extends StatefulWidget {
  const GuestPage({super.key});

  @override
  GuestPageState createState() => GuestPageState();
}

class GuestPageState extends State<GuestPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<Guest>> _discoverListings;
  final TextEditingController _searchController = TextEditingController();
  List<Property> _searchResults = [];
  bool _isSearching = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _discoverListings = GuestApiService.fetchProperties();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _searchProperties(String query) async {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
      });
      return;
    }
    try {
      final results = await SearchApiService.searchProperties(query);
      setState(() {
        _searchResults = results;
        _isSearching = true;
      });
    } catch (e) {
      debugPrint('Search failed: $e');
    }
  }

  void _onBottomNavBarTapped(int index) {
    if (index == 1) {
      _showPermissionDeniedDialog(); // Ask for permission when tapping index 1
    } else if (index == 0) {
      // Navigate to a different screen or handle as needed
    } else {
      _showPermissionDeniedDialog(); // For other indices, show permission dialog
    }
  }

  void _openWebView(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewerScreen(url: url)),
    );
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CustomColors.appBeigeColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Center(child: Text("Access Denied")),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("No permission to view content.",
                style: TextStyle(fontSize: 16), textAlign: TextAlign.center),
            SizedBox(height: 20),
            Text("Please log in or sign up.",
                style: TextStyle(color: Colors.black),
                textAlign: TextAlign.center),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: CustomColors.goldenColor,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(
              "Log In / Sign Up",
              style: TextStyle(color: Colors.black),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (context) => const StartedScreen()),
                  (Route<dynamic> route) => false);
              // Navigator.push(context,
              //     MaterialPageRoute(builder: (context) => StartedScreen()));
            },
          ),
          TextButton(
            child: const Text("Cancel", style: TextStyle(color: Colors.black)),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(Guest guest) {
    return SizedBox(
      width: double.infinity,
      height: 250,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    guest.propertyImageURL,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    color: Colors.black
                        .withOpacity(0.4), // Adjust opacity as needed
                  ),
                ],
              ),
            ),
          ),
          if (!guest.isPermission)
            Positioned(
              top: 20,
              left: 30,
              child: GestureDetector(
                onTap: () {
                  _showPermissionDeniedDialog();
                },
                child: Image.asset(
                  'assets/whitelock.png',
                  height: 30,
                  width: 20,
                ),
              ),
            ),
          Positioned(
            top: 20,
            right: 30,
            child: Row(
              children: [
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    if (guest.isPermission) {
                      _openWebView(guest.buttonURL);
                    } else {
                      _showPermissionDeniedDialog();
                    }
                  },
                  child: Image.asset(
                    'assets/view.png',
                    height: 30,
                    width: 20,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 70,
            left: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  toBeginningOfSentenceCase(guest.propertyName) ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    shadows: [
                      Shadow(
                        offset: const Offset(2.0, 2.0),
                        blurRadius: 3.0,
                        color: Colors.black.withOpacity(0.9),
                      ),
                    ],
                  ),
                ),
                Text(
                  toBeginningOfSentenceCase(
                        guest.categoryTitle,
                      ) ??
                      '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Actor',
                    shadows: [
                      Shadow(
                        offset: const Offset(2.0, 2.0),
                        blurRadius: 3.0,
                        color: Colors.black.withOpacity(0.9),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                Container(
                  width: 121,
                  height: 35,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xffF8F3ED), Color(0xffEBE3D8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(15)),
                  ),
                  child: const Center(
                    child: Text(
                      "Look Before You Book",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Actor',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final property = _searchResults[index];
        return ListTile(
          leading: Image.network(property.imageUrl),
          title: Text(
            toBeginningOfSentenceCase(property.propertyName) ?? '',
          ),
          subtitle: Text(
            toBeginningOfSentenceCase(property.categoryTitle) ?? '',
          ),
          onTap: () {
            // Handle property tap
          },
        );
      },
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const GuestCustomDrawer(),
      backgroundColor: const Color(0xFFF8F3ED),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFF8F3ED),
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                _scaffoldKey.currentState
                    ?.openDrawer(); // Open the drawer when tapped
              },
            ),
            const SizedBox(
              width: 10,
            ),
            Transform.translate(
              offset: const Offset(0, -5),
              child: Image.asset(
                'assets/app_logo.png',
                height: 70,
                width: 40,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 30),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "What's Your Next Journey in VR?",
                    hintStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide:
                          const BorderSide(color: Colors.white, width: 1.0),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide:
                          const BorderSide(color: Colors.white, width: 1.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                      borderSide:
                          const BorderSide(color: Colors.white, width: 1.0),
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.black),
                    suffixIcon: _isSearching // Added suffixIcon
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSearch,
                          )
                        : null,
                  ),
                  onSubmitted: _searchProperties,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 15.0),
            child: Container(
              color: const Color(0xFFF8F3ED),
              child: const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10.0),
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : TabBarView(
                    controller: _tabController,
                    children: [
                      FutureBuilder<List<Guest>>(
                        future: _discoverListings,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white));
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text('No properties found.'));
                          } else {
                            return ListView.builder(
                              itemCount: snapshot.data!.length,
                              itemBuilder: (context, index) {
                                final guest = snapshot.data![index];
                                return _buildListItem(guest);
                              },
                            );
                          }
                        },
                      ),
                      Container(), // Other tabs can be customized similarly
                      Container(),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: CustomNavBar(onChange: _onBottomNavBarTapped),
    );
  }
}
