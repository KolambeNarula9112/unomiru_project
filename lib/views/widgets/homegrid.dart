import 'package:flutter/material.dart';
import 'package:unomiru/views/widgets/comingsoon_widget.dart';
import '../../config/colors.dart';
import 'customhome_tabbar.dart';

class HomeGrid extends StatelessWidget {
  final int selectedTabIndex;
  final List<Map<String, dynamic>> gridItems;
  final ValueChanged<int> onTabChanged;
  // final Function(int) onItemTapped;

  const HomeGrid({super.key, 
    required this.selectedTabIndex,
    required this.gridItems,
    required this.onTabChanged,
    // required this.onItemTapped,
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
                        onTap: () => _onItemTapped(context, item),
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

  void _onItemTapped(BuildContext context, Map<String, dynamic> item) {
    if (item['route'] is Widget) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => item['route'],
        ),
      );
    } else {
      showComingSoonDialog(context);
    }
  }
}
