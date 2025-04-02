import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

Widget buildCustomTab(String text, {bool isFirst = false}) {
  return Container(
    margin: EdgeInsets.only(
      left: isFirst ? 0.0 : 1.0,
      right: 0.0,
    ),
    padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 5.0),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xffF8F3ED), Color(0xffEBE3D8), Color(0xffF8F3ED)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(15.0),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.5),
          spreadRadius: 1,
          blurRadius: 3,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Center(
      child: Text(
        text,
        style: const TextStyle(
          color: CustomColors.blackColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
