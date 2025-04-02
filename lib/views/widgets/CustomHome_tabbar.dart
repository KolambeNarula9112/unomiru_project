
import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

class CustomTabBar extends StatefulWidget {
  final Function(int) onTabChanged;

  const CustomTabBar({super.key, required this.onTabChanged});

  @override
  CustomTabBarState createState() => CustomTabBarState();
}

class CustomTabBarState extends State<CustomTabBar>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      widget.onTabChanged(tabController.index);
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabBar(
          controller: tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.black,
          labelStyle: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w400, fontFamily: 'Montaga'),
          labelPadding: EdgeInsets.zero,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.only(top: 10),
          indicatorWeight: 5.0,
          indicatorColor: CustomColors.goldenColor,
          tabs: [
            Container(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(
                    blurRadius: 6,
                    spreadRadius: 1,
                    color: Colors.grey.withOpacity(0.5),
                    offset: const Offset(0, 6))
              ], color: CustomColors.appBeigeColor),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'DISCOVER',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: CustomColors.fontColor),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(
                    blurRadius: 6,
                    spreadRadius: 1,
                    color: Colors.grey.withOpacity(0.5),
                    offset: const Offset(0, 6))
              ], color: CustomColors.appBeigeColor),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'COMMUNITY',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: CustomColors.fontColor),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(
                    blurRadius: 6,
                    spreadRadius: 1,
                    color: Colors.grey.withOpacity(0.5),
                    offset: const Offset(0, 6))
              ], color: CustomColors.appBeigeColor),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'TRAINING',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: CustomColors.fontColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
