import 'package:e_commerce/const/all_sizes.dart';
import 'package:flutter/material.dart';

class AllStyles {

  static final headingTextStyle = TextStyle(
    fontSize: AllSizes.large + 4,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  static final titleTextStyle = TextStyle(
    fontSize: AllSizes.medium,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static final subtitleTextStyle = TextStyle(
    fontSize: AllSizes.small,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w500,
    color: Color(0xff9E9E9E),
  );

  static final descriptionTextStyle = TextStyle(
    fontSize: AllSizes.small,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w400,
    color: Colors.black,
  );

    static final bodyTextStyle = TextStyle(
    fontSize: AllSizes.small,
    fontFamily: 'Poppins',
    fontWeight: FontWeight.w400,
    color: Colors.black,
  );
}
