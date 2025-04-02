import 'package:fluid_bottom_nav_bar/fluid_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

class CustomNavBar extends StatefulWidget {
  final Function(int) onChange;
  const CustomNavBar({super.key, required this.onChange});

  @override
  CustomNavBarState createState() => CustomNavBarState();
}

class CustomNavBarState extends State<CustomNavBar> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FluidNavBar(
        style: FluidNavBarStyle(
          barBackgroundColor: CustomColors.appBeigeColor,
        ),
        onChange: (index) {
          setState(() {
            currentIndex = index;
          });

          // Pass the selected index back to parent widget (HomeScreen)
          widget.onChange(index);
        },
        icons: [
          FluidNavBarIcon(
            svgPath: "assets/bottombar/discover-circle.svg",
            extras: {"label": "nav"},
            backgroundColor: CustomColors.appBeigeColor,
            selectedForegroundColor: Colors.black,
            unselectedForegroundColor: Colors.black,
          ),
          FluidNavBarIcon(
            extras: {"label": "book"},
            svgPath: "assets/bottombar/book.svg",
            backgroundColor: CustomColors.appBeigeColor,
            unselectedForegroundColor: Colors.black,
          ),
          FluidNavBarIcon(
            svgPath: "assets/bottombar/group.svg",
            extras: {"label": "home"},
            backgroundColor: CustomColors.appBeigeColor,
            unselectedForegroundColor: Colors.black,
          ),
          // FluidNavBarIcon(
          //   extras: {"label": "chat"},
          //   svgPath: "assets/bottombar/chat.svg",
          //   backgroundColor: CustomColors.appBeigeColor,
          //   unselectedForegroundColor: Colors.black,
          // ),
          // FluidNavBarIcon(
          //   svgPath: "assets/bottombar/profile.svg",
          //   extras: {"label": "profile"},
          //   backgroundColor: CustomColors.appBeigeColor,
          //   unselectedForegroundColor: Colors.black,
          // ),
        ],
      ),
    );
  }
}
