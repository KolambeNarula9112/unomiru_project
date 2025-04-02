import 'package:flutter/material.dart';
import 'package:fluid_bottom_nav_bar/fluid_bottom_nav_bar.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/views/screen/hospitality.dart';
import 'package:unomiru/views/screen/learning_screen.dart';
import 'package:unomiru/views/screen/opportunity_screen.dart';

class BottomBar extends StatefulWidget {
  const BottomBar({super.key});

  @override
  State<BottomBar> createState() => _ProBottomBarState();
}

class _ProBottomBarState extends State<BottomBar>
    with AutomaticKeepAliveClientMixin {
  final PageController _pageController = PageController(initialPage: 0);
  int _navigationIndex = 0;

  void openNotificationTab() {
    _pageController.jumpToPage(1);
    setState(() => _navigationIndex = 1);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(
      child: Scaffold(
        body: PageView(
          physics: const NeverScrollableScrollPhysics(),
          controller: _pageController,
          onPageChanged: (value) {
            setState(() => _navigationIndex = value);
          },
          children: const [
            Hospitaliy(),
            LearningScreen(),
            OpportunityScreen(),
          ],
        ),
        bottomNavigationBar: FluidNavBar(
          icons: [
            FluidNavBarIcon(
              svgPath: 'assets/bottombar/discover-circle.svg',
              extras: {"label": "nav"},
            ),
            FluidNavBarIcon(
              svgPath: 'assets/bottombar/book.svg',
              extras: {"label": "book"},
            ),
            FluidNavBarIcon(
              svgPath: 'assets/bottombar/group.svg',
              extras: {"label": "home"},
            ),
            // FluidNavBarIcon(
            //   svgPath: 'assets/bottombar/chat.svg',
            //   extras: {"label": "chat"},
            // ),
            // FluidNavBarIcon(
            //   svgPath: "assets/bottombar/profile.svg",
            //   extras: {"label": "profile"},
            // ),
          ],
          onChange: _handleNavigationChange,
          style: const FluidNavBarStyle(
            barBackgroundColor: CustomColors.backgroundColor,
            iconSelectedForegroundColor: Colors.black,
            iconUnselectedForegroundColor: Colors.black,
          ),
          scaleFactor: 1.5,
          defaultIndex: _navigationIndex,
        ),
      ),
    );
  }

  void _handleNavigationChange(int index) {
    setState(() {
      _navigationIndex = index;
      _pageController.jumpToPage(index);
    });
  }
}
