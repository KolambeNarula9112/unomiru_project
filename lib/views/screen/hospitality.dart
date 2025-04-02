import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/models/property_model.dart';
import 'package:unomiru/services/search_api_service.dart';
import 'package:unomiru/views/screen/detail_screen.dart';
import 'package:unomiru/views/screen/viewer_screen.dart';
import 'package:unomiru/views/widgets/custom_drawer_widget.dart';
import 'package:unomiru/views/widgets/menuicon_menu_widget.dart';
import '../../services/discover_home_services.dart';

class Hospitaliy extends StatefulWidget {
  const Hospitaliy({super.key});

  @override
  HospitaliyState createState() => HospitaliyState();
}

class HospitaliyState extends State<Hospitaliy>
    with SingleTickerProviderStateMixin {
  late Future<List<Property>> _discoverListings;
  final TextEditingController _searchController = TextEditingController();
  List<Property> _searchResults = [];
  bool _isSearching = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ValueNotifier<Color> _menuIconColor =
      ValueNotifier<Color>(Colors.black);
  late TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    _discoverListings = DiscoverApiService.fetchDiscoverListings();
  }

  @override
  void dispose() {
    _tabController.dispose(); // Dispose of the TabController
    _searchController.dispose();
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

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
    });
  }

  void _openWebView(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewerScreen(url: url)),
    );
  }

  Widget _buildListItem(Property property) {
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
                child: // In _buildListItem method, replace the Image.network with:
                    Image.network(
                  property.imageUrl,
                  fit: BoxFit.cover,
                  color: const Color.fromRGBO(255, 255, 255, 0.7),
                  colorBlendMode: BlendMode.modulate,
                  loadingBuilder: (BuildContext context, Widget child,
                      ImageChunkEvent? loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: CustomColors.goldenColor,
                        ),
                      ),
                    );
                  },
                )),
          ),
          Positioned(
            top: 20,
            right: 30,
            child: GestureDetector(
              onTap: () {
                _openWebView(property.buttonUrl);
              },
              child: Image.asset(
                'assets/view.png',
                height: 30,
                width: 20,
              ),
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
                  toBeginningOfSentenceCase(property.propertyName) ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    shadows: [
                      Shadow(
                        offset: const Offset(2.0, 2.0),
                        blurRadius: 3.0,
                        color: CustomColors.blackColor
                            .withOpacity(0.9), // Shadow color with opacity
                      ),
                    ],
                  ),
                ),
                Text(
                  toBeginningOfSentenceCase(property.categoryTitle) ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Actor',
                    shadows: [
                      Shadow(
                        offset: const Offset(2.0, 2.0),
                        blurRadius: 3.0,
                        color: CustomColors.blackColor.withOpacity(0.9),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 50,
                ),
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
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  DetailScreen(propertyId: property.vr360Id)),
                        );
                      },
                      child: const Text(
                        "Look Before You Book",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Actor',
                        ),
                      ),
                    ),
                  ),
                )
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
          ), //(property.propertyName),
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

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: CustomColors.goldenColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Loading...',
            style: TextStyle(
              color: Colors.black.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        FutureBuilder<List<Property>>(
          future: _discoverListings,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoader();
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red.withOpacity(0.8),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading data\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.6),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _discoverListings =
                              DiscoverApiService.fetchDiscoverListings();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CustomColors.goldenColor,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.inbox,
                      size: 48,
                      color: Colors.black.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No properties available',
                      style: TextStyle(
                        color: Colors.black.withOpacity(0.6),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final property = snapshot.data![index];
                return _buildListItem(property);
              },
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: const Color(0xFFF8F3ED),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFF8F3ED),
        elevation: 0,
        title: Row(
          children: [
            CustomMenuIcon(
              scaffoldKey: _scaffoldKey,
              colorNotifier: _menuIconColor,
            ),
            const SizedBox(width: 10),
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
                  onChanged: (value) {
                    _searchProperties(value);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20.0),
          Expanded(
            child: _isSearching ? _buildSearchResults() : _buildTabContent(),
          ),
        ],
      ),
    );
  }
}
