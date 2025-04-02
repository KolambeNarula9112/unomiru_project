import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/views/widgets/bottombar_widget.dart';

import '../../models/discover_intro_model.dart';
import '../../services/discovery_intro_service.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  DiscoveryScreenState createState() => DiscoveryScreenState();
}

class DiscoveryScreenState extends State<DiscoveryScreen> {
  late Future<List<Tag>> _tagsFuture;
  bool _showAllTags = false; // State to track whether to show all tags
  final PageController _pageController = PageController();
  final List<int> _selectedTagIds = [];

  @override
  void initState() {
    super.initState();
    _tagsFuture = DiscoverIntroApiService.fetchTags();
  }

  void _handleTagSelection(int tagId) {
    setState(() {
      if (_selectedTagIds.contains(tagId)) {
        _selectedTagIds.remove(tagId);
        debugPrint("Tag unselected: $tagId");
      } else if (_selectedTagIds.length < 5) {
        _selectedTagIds.add(tagId);
        debugPrint("Tag selected: $tagId");
      } else {
        // Show an error message or a snackbar to inform the user
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You can select up to 5 tags only.'),
          ),
        );
      }
    });
  }

  Future<void> _postSelectedTags() async {
    try {
      final response = await DiscoverIntroApiService.postSelectedTags(_selectedTagIds);
      debugPrint('API Response: ${response.body}');
    } catch (e) {
      debugPrint('Error posting selected tags: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.appBeigeColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 150),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/logo-without-name.png',
                      height: 50,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const BottomBar()),
                        );
                      },
                      child: const Text('Skip', style: TextStyle(color: CustomColors.lightfontColor, fontSize: 16)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  children: [
                    buildTagSelectionScreen(),
                    buildIconSelectionScreen(),
                  ],
                ),
              ),
              Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_rounded, color: CustomColors.fontColor, size: 20),
                        onPressed: () {
                          if (_pageController.page!.toInt() == 1) {
                            _pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: 2,
                    effect: JumpingDotEffect(
                      dotColor: CustomColors.fontColor.withOpacity(0.5),
                      activeDotColor: CustomColors.indicatorcolor,
                      dotHeight: 12,
                      dotWidth: 12,
                      verticalOffset: 5,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_pageController.page!.toInt() == 0) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    _postSelectedTags();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const BottomBar()),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: CustomColors.goldenColor,
                  fixedSize: const Size(250, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Next',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                    color: CustomColors.whiteColor,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTagSelectionScreen() {
    return Column(
      children: [
        const SizedBox(height: 20),
        const Text(
          'Are You Ready to\n Discover the Future?',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w400, color: CustomColors.fontColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.only(right: 70),
          child: Text(
            'Pick 5 Customize Discover the Future?',
            style: TextStyle(fontSize: 16, color: CustomColors.fontColor, fontWeight: FontWeight.w400),
          ),
        ),
        const SizedBox(height: 20),
        Flexible(
          child: FutureBuilder<List<Tag>>(
            future: _tagsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No tags found'));
              }

              final tags = snapshot.data!;
              List<Tag> displayedTags;

              if (_showAllTags) {
                // Include "See All" tag when showing all tags
                displayedTags = [Tag(tagId: 0, tagName: 'see_all', title: 'See All')] + tags;
              } else {
                // Show only the first five tags and the "See All" tag
                displayedTags = [Tag(tagId: 0, tagName: 'see_all', title: 'See All')] + tags.take(5).toList();
              }

              return SingleChildScrollView(
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  alignment: WrapAlignment.center,
                  children: displayedTags.map((tag) {
                    return ChoiceChip(
                      backgroundColor: CustomColors.appBeigeColor,
                      label: Text(
                        tag.title,
                        style:
                            const TextStyle(fontSize: 17, fontWeight: FontWeight.w400, color: CustomColors.mediumblack),
                      ),
                      selected: _selectedTagIds.contains(tag.tagId),
                      onSelected: (selected) {
                        if (tag.tagName == 'see_all') {
                          setState(() {
                            _showAllTags = !_showAllTags;
                          });
                        } else {
                          _handleTagSelection(tag.tagId);
                        }
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(4, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  width: 120, 
                  height: 150, 
                  decoration: BoxDecoration(
                    color: Colors.grey[300], 
                    borderRadius: BorderRadius.circular(15.0),
                    image: DecorationImage(
                      image: AssetImage('assets/destination${index + 1}.png'), // Replace with your image paths
                      fit: BoxFit.cover, 
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget buildIconSelectionScreen() {
    
    final List<String> imagePaths = [
      'assets/d1.png',
      'assets/d2.png',
      'assets/d3.png',
      'assets/d4.png',
      'assets/d5.png',
      'assets/d6.png',
    ];

    return Column(
      children: [
        const SizedBox(height: 20),
        const Text(
          "What's Your Dream Destination?",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w400,
            color: CustomColors.fontColor,
          ),
          textAlign: TextAlign.center,
        ),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: 0.57,
              crossAxisCount: 3,
              crossAxisSpacing: 20,
              mainAxisSpacing: 25,
            ),
            itemCount: imagePaths.length,
            itemBuilder: (context, index) {
              return Transform.translate(
                offset: Offset(0, (index == 1 || index == 4) ? 40.0 : 10.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15.0),
                  child: Image.asset(
                    imagePaths[index],
                    fit: BoxFit.cover, 
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
