import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/services/detail_service.dart';
import 'package:unomiru/views/screen/rating_screen.dart';
import 'package:http/http.dart' as http;

class PropertyDetailBottomSheet extends StatefulWidget {
  final bool isInWishlist;
  final Future<void> Function() toggleWishlist;
  final int propertyId;

  const PropertyDetailBottomSheet(
      {super.key,
      required this.isInWishlist,
      required this.toggleWishlist,
      required this.propertyId});

  @override
  PropertyDetailBottomSheetState createState() =>
      PropertyDetailBottomSheetState();
}

class PropertyDetailBottomSheetState extends State<PropertyDetailBottomSheet> {
  Map<String, dynamic>? property;
  bool isLoading = true;
  Set<int> wishlistIds = {};
  bool isInWishlist = false;
  bool isLoadingWishlist = false;
  String? descriptionBeforeHighlights;
  @override
  void initState() {
    super.initState();
    isInWishlist = widget.isInWishlist;
    fetchPropertyDetails();
    _loadWishlist();
  }

  Future<void> fetchPropertyDetails() async {
    try {
      final fetchedProperty =
          await DetailApiService.fetchPropertyDetails(widget.propertyId);
      print("Fetched Property Details: $fetchedProperty");
      setState(() {
        property = fetchedProperty;
        isLoading = false;
      });
    } catch (e) {
      throw Exception('Error occurred: $e');
    }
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

  Future<void> _toggleWishlist() async {
    setState(() {
      isLoadingWishlist = true;
    });

    try {
      String? token = await Constants.getToken();
      final url =
          'https://services.unomiru.com/api/wishlist/${widget.propertyId}';

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 200) {
          setState(() {
            isInWishlist = !isInWishlist;

            if (wishlistIds.contains(widget.propertyId)) {
              wishlistIds.remove(widget.propertyId);
            } else {
              wishlistIds.add(widget.propertyId);
            }

            _saveWishlist(); // Save updated wishlist to SharedPreferences
          });
        }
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

  void handleWishlistToggle() {
    _toggleWishlist();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 470,
        padding:
            const EdgeInsets.only(left: 10, top: 16, right: 10, bottom: 10),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/hotel.png',
                        height: 60,
                        width: 60,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 30,
                            width: 140,
                            child: Text(
                              property!['PropertyName']?.toUpperCase() ?? '',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                                color: CustomColors.blackColor,
                                fontFamily: "Montaga",
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Transform.translate(
                            offset: const Offset(0, -5),
                            child: SizedBox(
                              width: 140,
                              child: Row(
                                children: [
                                  Text(
                                    property!['CityName']?.toUpperCase() ?? '',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: CustomColors.blackColor,
                                      fontFamily: "Montaga",
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  const Text(","),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    property!['Country']?.toUpperCase() ==
                                            'UNITED ARAB EMIRATES'
                                        ? 'UAE'
                                        : property!['Country']?.toUpperCase() ??
                                            '',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: CustomColors.blackColor,
                                      fontFamily: "Montaga",
                                    ),
                                  )
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Transform.translate(
                        offset: const Offset(-5, 0),
                        child: Container(
                          width: 2,
                          height: 35,
                          color: CustomColors.blackColor,
                        ),
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      SizedBox(
                        width: 110,
                        height: 80,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              toBeginningOfSentenceCase(
                                      property!['CategoryTitle']) ??
                                  '',
                              // property!['CategoryTitle'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: CustomColors.blackColor,
                                fontFamily: "Montaga",
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(left: 0),
                              child: Row(
                                children: [
                                  ...List.generate(5, (index) {
                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ReviewPage(
                                                propertyId: widget.propertyId),
                                          ),
                                        );
                                      },
                                      child: const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 18,
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Text(
                      // ?? '',
                      property!['PropertyDescription'],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: CustomColors.blackColor,
                        fontFamily: "Montaga",
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20, right: 20),
                    child: Text("Key Features Included:"),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...property!['PropertyFeatures']
                            .split(',')
                            .map((feature) => Row(
                                  children: [
                                    const Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: Colors.black,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        feature.trim(),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: CustomColors.blackColor,
                                          fontFamily: "Montaga",
                                        ),
                                      ),
                                    ),
                                  ],
                                ))
                            .toList(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          const String contentToShare =
                              "Check out this amazing property!";
                          Share.share(contentToShare);
                        },
                        child: Container(
                          width: 80,
                          height: 40,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xffB7B7B7)),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(40)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/export.png',
                                  height: 20,
                                  width: 20,
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  "Share",
                                  style: TextStyle(
                                    color: Color(0xff646464),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 20,
                      ),
                      Container(
                        width: 80,
                        height: 40,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xffB7B7B7)),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(40)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: GestureDetector(
                            onTap: handleWishlistToggle,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                isLoadingWishlist
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2))
                                    : (wishlistIds.contains(widget.propertyId)
                                        ? const Icon(Icons.bookmark,
                                            size: 20,
                                            color: CustomColors.goldenColor)
                                        : const Icon(Icons.bookmark_border,
                                            size: 20, color: Colors.grey)),
                                const SizedBox(width: 10),
                                Text(
                                  (wishlistIds.contains(widget.propertyId)
                                      ? "Saved"
                                      : "Save"),
                                  style: const TextStyle(
                                    color: Color(0xff646464),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 20,
                      ),
                      Container(
                        width: 80,
                        height: 40,
                        decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xffB7B7B7)),
                            borderRadius:
                                const BorderRadius.all(Radius.circular(40))),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/points.png',
                                height: 20,
                                width: 20,
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              const Text(
                                "100pts",
                                style: TextStyle(
                                    color: Color(0xff646464),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 300,
                          height: 50,
                          decoration: const BoxDecoration(
                            color: CustomColors.goldenColor,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: const Center(
                            child: Text(
                              'Look Before You Book',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
