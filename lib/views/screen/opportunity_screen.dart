import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/models/opportunity_model.dart';
import 'package:unomiru/services/opportunity_api_services.dart';
import 'package:unomiru/views/screen/common_scanner.dart';
import 'package:unomiru/views/screen/sync_list_screen.dart';
import 'package:unomiru/views/screen/view_opportunity_screen.dart';
import 'package:http/http.dart' as http;
import 'package:unomiru/views/widgets/custom_drawer_widget.dart';
import 'package:unomiru/views/widgets/menuicon_menu_widget.dart';

class OpportunityScreen extends StatefulWidget {
  const OpportunityScreen({super.key});

  @override
  State<OpportunityScreen> createState() => _OpportunityScreenState();
}

class _OpportunityScreenState extends State<OpportunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late Future<List<OpportunityModel>> _futureOpportunities;
  late Future<List<OpportunityModel>> _futureuserOpportunities;
  bool isLoadingWishlist = false;
  Set<int> wishlistIds = {};
  int currentindex = 0;
  bool _isSearching = false;
  List<OpportunityModel> _searchResults = [];
  final TextEditingController _searchController = TextEditingController();
  bool isLoading = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ValueNotifier<Color> _menuIconColor =
      ValueNotifier<Color>(Colors.black);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _futureuserOpportunities = OpportunityAPIService.getOpportunities();
    _futureOpportunities = OpportunityAPIService.fetchProperties();
    _loadWishlist();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final savedWishlist = prefs.getStringList('wishlist') ?? [];
    setState(() {
      wishlistIds = savedWishlist.map((e) => int.parse(e)).toSet();
    });
  }

  Future<void> _saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final wishlistList = wishlistIds.map((e) => e.toString()).toList();
    prefs.setStringList('wishlist', wishlistList);
  }

  Future<void> _toggleWishlist(int propertyID) async {
    final url = 'https://services.unomiru.com/api/wishlist/$propertyID';

    setState(() {
      isLoadingWishlist = true;
    });

    try {
      String? token = await Constants.getToken();
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        setState(() {
          if (jsonResponse['status'] == 200) {
            if (wishlistIds.contains(propertyID)) {
              wishlistIds.remove(propertyID);
            } else {
              wishlistIds.add(propertyID);
            }
            _saveWishlist(); // Save updated wishlist to SharedPreferences
          }
        });
      } else {
        debugPrint('Failed to update wishlist: ${response.reasonPhrase}');
      }
    } catch (e) {
      debugPrint('Exception: $e');
    } finally {
      setState(() {
        isLoadingWishlist = false;
      });
    }
  }

  void _searchProperties(String query) {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    Future<List<OpportunityModel>> selectedFutureOpportunities =
        _tabController.index == 0
            ? _futureOpportunities
            : _futureuserOpportunities;

    selectedFutureOpportunities.then((opportunities) {
      List<OpportunityModel> results = opportunities
          .where((opportunity) =>
              opportunity.companyName != null &&
              opportunity.companyName!
                  .toLowerCase()
                  .contains(query.toLowerCase()))
          .toList();

      setState(() {
        _isSearching = true;
        _searchResults = results;
      });
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
    });
  }

  Future<void> _refreshOpportunities() async {
    setState(() {
      isLoading = true;
    });
    _futureuserOpportunities = OpportunityAPIService.getOpportunities();
    _futureOpportunities = OpportunityAPIService.fetchProperties();
    await Future.wait([_futureuserOpportunities, _futureOpportunities]);
    setState(() {
      isLoading = false;
    });
  }

  String? _getShortenedAddress(String? address) {
    if (address == null || address.isEmpty) {
      return 'No Address'; // Return a default message if the address is null or empty
    }

    // Initialize variables
    String shortenedAddress = '';

    // Split the address into words
    List<String> words = address.split(' ');

    // Iterate through the words and build the shortened address
    for (String word in words) {
      if ((shortenedAddress.length + word.length + 1) > 15) {
        // If adding the next word exceeds 20 characters, break the loop
        break;
      }
      // Append the word to shortenedAddress
      shortenedAddress += (shortenedAddress.isEmpty ? '' : ' ') + word;
    }

    // Check if we need to append ellipses
    if (shortenedAddress.length < address.length) {
      shortenedAddress +=
          '...'; // Append ellipses if the original address was longer
    }

    return shortenedAddress; // Return the final shortened address
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: CustomColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: CustomColors.background,
        elevation: 0,
        title: Row(
          children: [
            CustomMenuIcon(
                scaffoldKey: _scaffoldKey, colorNotifier: _menuIconColor),
            const SizedBox(width: 10),
            Image.asset(
              'assets/app_logo.png',
              height: 70,
              width: 40,
            ),
            const Spacer(),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Search",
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
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 5.0, horizontal: 10.0),
                ),
                onSubmitted: _searchProperties,
              ),
            )
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: Row(
                        children: [
                          // GestureDetector(
                          //   onTap: () {
                          //     Navigator.of(context).pop();
                          //   },
                          //   child: const Icon(
                          //     Icons.arrow_back,
                          //   ),
                          // ),
                          const SizedBox(
                            width: 10,
                          ),
                          Container(
                            width: 94,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: CustomColors.goldenColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add,
                                    color: CustomColors.whiteColor, size: 14),
                                const SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const CommonScannerScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "Add New",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: CustomColors.whiteColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const SyncListScreen()));
                            },
                            child: Container(
                              width: 94,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: CustomColors.greyColor,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.sync_outlined,
                                      color: CustomColors.whiteColor, size: 14),
                                  SizedBox(width: 5),
                                  Text(
                                    "Sync",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: CustomColors.whiteColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Row(
                  children: [],
                ),
                const SizedBox(height: 5),
                TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'Myself'),
                    Tab(text: 'Others'),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      FutureBuilder<List<OpportunityModel>>(
                        future: _futureOpportunities,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return const Center(
                                child: Text(('No properties added yet.')));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text('No properties added yet.'));
                          }

                          final opportunities = snapshot.data!
                            ..sort(
                                (a, b) => b.createdAt.compareTo(a.createdAt));

                          final List<OpportunityModel> displayList =
                              _isSearching ? _searchResults : opportunities;

                          if (_isSearching && displayList.isEmpty) {
                            return const Center(
                                child: Text('No properties found.'));
                          }
                          return RefreshIndicator(
                            onRefresh: _refreshOpportunities,
                            child: ListView.builder(
                              itemCount: displayList.length,
                              itemBuilder: (context, index) {
                                final opportunity = displayList[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                  child: Container(
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffF5F5F5),
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.shade300,
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        opportunity.propertyImageURL != null
                                            ? ClipOval(
                                                child: Image.network(
                                                  opportunity.propertyImageURL!,
                                                  width: 50,
                                                  height: 50,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      const Icon(
                                                    Icons.house_outlined,
                                                    size: 50,
                                                    color: CustomColors
                                                        .goldenColor,
                                                  ),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.house,
                                                size: 50,
                                                color: CustomColors.goldenColor,
                                              ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                opportunity.companyName ??
                                                    'No Name',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Row(
                                                children: [
                                                  const Icon(
                                                      Icons
                                                          .location_on_outlined,
                                                      size: 16,
                                                      color: Colors.grey),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    opportunity.address ??
                                                        'No Address',
                                                    style: const TextStyle(
                                                        color: CustomColors
                                                            .blackColor,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 10),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star,
                                                      size: 16,
                                                      color: Colors.amber),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    '${opportunity.averageRating}',
                                                    style: const TextStyle(
                                                        color: Colors.grey,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 14),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              onPressed: () => _toggleWishlist(
                                                  opportunity.propertyID),
                                              icon: Icon(
                                                wishlistIds.contains(
                                                        opportunity.propertyID)
                                                    ? Icons.favorite
                                                    : Icons.favorite_outline,
                                                color: Colors.red,
                                                size: 30,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                IconButton(
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            ViewOpportunityScreen(
                                                          opportunityData:
                                                              opportunity,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  icon: const Icon(
                                                      Icons.visibility,
                                                      color: Colors.grey,
                                                      size: 20),
                                                ),
                                                const SizedBox(width: 5),
                                                IconButton(
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              CommonScannerScreen(
                                                            opportunityData:
                                                                opportunity,
                                                          ),
                                                        ),
                                                      ).then((val) {
                                                        debugPrint(
                                                            'back from scanner $val');
                                                        if (val) {
                                                          _refreshOpportunities();
                                                        }
                                                      });
                                                    },
                                                    icon:
                                                        const Icon(Icons.edit))
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                      FutureBuilder<List<OpportunityModel>>(
                        future: _futureuserOpportunities,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return const Center(
                                child: Text(('No properties added yet.')));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text('No opportunities found'));
                          }

                          final opportunities = snapshot.data!
                            ..sort(
                                (a, b) => b.createdAt.compareTo(a.createdAt));

                          final List<OpportunityModel> displayList =
                              _isSearching ? _searchResults : opportunities;

                          if (_isSearching && displayList.isEmpty) {
                            return const Center(
                                child: Text('No properties found.'));
                          }

                          return RefreshIndicator(
                            onRefresh: _refreshOpportunities,
                            child: ListView.builder(
                              itemCount: displayList.length,
                              itemBuilder: (context, index) {
                                final opportunity = displayList[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 10),
                                  child: Container(
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffF5F5F5),
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.shade300,
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        opportunity.propertyImageURL != null
                                            ? ClipOval(
                                                child: Image.network(
                                                  opportunity.propertyImageURL!,
                                                  width: 50,
                                                  height: 50,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error,
                                                          stackTrace) =>
                                                      const Icon(
                                                    Icons.house_outlined,
                                                    size: 50,
                                                    color: CustomColors
                                                        .goldenColor,
                                                  ),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.house,
                                                size: 50,
                                                color: CustomColors.goldenColor,
                                              ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                opportunity.companyName ??
                                                    'No Name',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  const Icon(
                                                      Icons
                                                          .location_on_outlined,
                                                      size: 16,
                                                      color: Colors.grey),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    _getShortenedAddress(
                                                            opportunity
                                                                .address) ??
                                                        'No Address',
                                                    style: const TextStyle(
                                                      color: CustomColors
                                                          .blackColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star,
                                                      size: 16,
                                                      color: Colors.amber),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    '${opportunity.averageRating}',
                                                    style: const TextStyle(
                                                        color: Colors.grey,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 14),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              onPressed: () => _toggleWishlist(
                                                  opportunity.propertyID),
                                              icon: Icon(
                                                wishlistIds.contains(
                                                        opportunity.propertyID)
                                                    ? Icons.favorite
                                                    : Icons.favorite_outline,
                                                color: Colors.red,
                                                size: 30,
                                              ),
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                IconButton(
                                                  onPressed: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            ViewOpportunityScreen(
                                                          opportunityData:
                                                              opportunity,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  icon: const Icon(
                                                      Icons.visibility,
                                                      color: Colors.grey,
                                                      size: 20),
                                                ),
                                                const SizedBox(width: 5),
                                                IconButton(
                                                    onPressed: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              CommonScannerScreen(
                                                            opportunityData:
                                                                opportunity,
                                                          ),
                                                        ),
                                                      ).then((val) {
                                                        if (val) {
                                                          _refreshOpportunities();
                                                        }
                                                      });
                                                    },
                                                    icon:
                                                        const Icon(Icons.edit))
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
