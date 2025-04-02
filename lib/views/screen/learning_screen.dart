import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/services/storage_services.dart';
import 'package:unomiru/views/widgets/custom_drawer_widget.dart';
import 'package:unomiru/views/widgets/menuicon_menu_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  LearningScreenState createState() => LearningScreenState();
}

class LearningScreenState extends State<LearningScreen> {
  final int _selectedIndex = 0;
  String searchQuery = '';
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

  Future<void> _launchURL(BuildContext context) async {
    const url = 'https://unomiru.com/learning.html#roadmap';

    try {
      // Create URI object
      final uri = Uri.parse(url);

      // Launch URL
      if (!await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      )) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Could not open the webpage. Please try again later.'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening webpage: ${e.toString()}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
        'Building LearningScreen - Username: $_username, Email: $_email');

    return Scaffold(
      backgroundColor: CustomColors.appBeigeColor,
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
                              image: AssetImage("assets/background.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    CustomMenuIcon(
                                        scaffoldKey: _scaffoldKey,
                                        colorNotifier: _menuIconColor),
                                    // Removed the search icon and text field section here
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
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "Welcome to the UnoMiru Certification Program in VR 360 photography!",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      "This comprehensive course is designed for VR enthusiasts eager to dive into the exciting world of immersive content creation. Whether you're a beginner or looking to enhance your skills, our program offers a structured pathway through essential techniques, from foundational photography to advanced VR methods.",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: CourseCard(
                                title: "Vr 360 Photography",
                                description: "Trending",
                                imageUrl: "assets/vr_photo.png",
                                launchURL: () => _launchURL(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class CourseCard extends StatelessWidget {
  final String title;
  final String description;

  final String imageUrl;
  final VoidCallback launchURL;

  const CourseCard({
    super.key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.launchURL,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0).copyWith(bottom: 15),
      child: Card(
        elevation: 5,
        shadowColor: Colors.black,
        color: CustomColors.appBeigeColor.withOpacity(0.8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0).copyWith(top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    imageUrl,
                    fit: BoxFit.cover,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Positioned(
              bottom: 15,
              right: 15,
              child: ElevatedButton(
                onPressed: launchURL,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Enroll Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
