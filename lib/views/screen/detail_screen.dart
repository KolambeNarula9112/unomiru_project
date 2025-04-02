// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/views/screen/save_bottomsheet.dart';
import 'package:unomiru/views/screen/viewer_screen.dart';
import '../../services/detail_service.dart';

class DetailScreen extends StatefulWidget {
  final int propertyId;

  const DetailScreen({super.key, required this.propertyId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Map<String, dynamic>? property;
  bool isLoading = true;
  bool isInWishlist = false;
  bool isLoadingWishlist = false;
  @override
  void initState() {
    super.initState();
    fetchPropertyDetails();
  }

  void _openWebView(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ViewerScreen(url: url)),
    );
  }

  Future<void> fetchPropertyDetails() async {
    try {
      final fetchedProperty =
          await DetailApiService.fetchPropertyDetails(widget.propertyId);
      setState(() {
        property = fetchedProperty;
        isLoading = false;
      });
      // Show PropertyDetailBottomSheet automatically after the data is fetched
      await Future.delayed(const Duration(milliseconds: 100));
      showModalBottomSheet(
        backgroundColor: CustomColors.appBeigeColor,
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return PropertyDetailBottomSheet(
            isInWishlist: isInWishlist, // Pass the current state
            toggleWishlist: _toggleWishlist, // Pass the toggle function
            propertyId: widget.propertyId,
          );
        },
      );
    } catch (e) {
      debugPrint('Error occurred: $e');
      throw Exception('Error occurred: $e');
    }
  }

  Future<void> _toggleWishlist() async {
    setState(() {
      isLoadingWishlist = true; // Show loading for wishlist
    });

    try {
      final response = await DetailApiService.addToWishlist(widget.propertyId);
      if (response['status'] == 200) {
        // Toggle wishlist status
        setState(() {
          debugPrint('Before toggle: $isInWishlist');
          isInWishlist = !isInWishlist;
          debugPrint('After toggle: $isInWishlist');
        });

        // Show confirmation message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(isInWishlist ? "Bookmark saved!" : "Bookmark removed!"),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        debugPrint('Error adding to wishlist: ${response['message']}');
      }
    } catch (e) {
      debugPrint('Exception: $e');
    } finally {
      setState(() {
        isLoadingWishlist = false; // Hide loading
      });
    }
  }

  void _showConnectDialog(String url) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: CustomColors.background,
          title: const Text('Connect to Headset'),
          content: const Text('Tap Next to proceed or Cancel to decline.'),
          actions: <Widget>[
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: CustomColors.goldenColor,
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(color: CustomColors.fontColor, fontSize: 14),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ViewerScreen(url: url),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: CustomColors.goldenColor,
              ),
              child: const Text(
                'Next',
                style: TextStyle(color: CustomColors.fontColor, fontSize: 14),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.background,
      appBar: AppBar(
        backgroundColor: CustomColors.background,
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: CustomColors.blackColor,
                  size: 15,
                ),
              ),
              const SizedBox(width: 10),
              Image.asset(
                'assets/app_logo.png',
                height: 35,
                width: 40,
              ),
            ],
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              alignment: Alignment.center,
              children: [
                Image.network(
                  property!['PropertyImageURL'],
                  height: 730,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  colorBlendMode: BlendMode.modulate,
                ),
                Positioned(
                  top: 240,
                  right: 20,
                  child: GestureDetector(
                    onTap: () {
                      _showConnectDialog(property!['ButtonURL']);
                    },
                    child: Image.asset(
                      'assets/vitual.png',
                      height: 35,
                      width: 40,
                    ),
                  ),
                ),
                Positioned(
                  top: 240,
                  left: 20,
                  child: GestureDetector(
                    onTap: () {
                      _openWebView(property!['ButtonURL']);
                    },
                    child: Image.asset(
                      'assets/view.png',
                      height: 35,
                      width: 40,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 50,
                  // left: 30,
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        backgroundColor: CustomColors.appBeigeColor,
                        context: context,
                        isScrollControlled: true,
                        builder: (context) {
                          return PropertyDetailBottomSheet(
                              isInWishlist:
                                  isInWishlist, // Pass the current state
                              toggleWishlist: _toggleWishlist,
                              propertyId:
                                  widget.propertyId // Pass the toggle function
                              );
                        },
                      );
                    },
                    child: Container(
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
                  ),
                ),
              ],
            ),
    );
  }
}
