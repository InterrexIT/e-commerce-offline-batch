import 'package:e_commerce/const/all_colors.dart';
import 'package:e_commerce/const/all_styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get/utils.dart';

class CustomButton extends StatelessWidget {
  final String title;
  final VoidCallback onPress;
  final double? width;
  final double height;
  final TextStyle? textStyle;

  const CustomButton({
    super.key,
    required this.title,
    required this.onPress,
    this.width,
    this.height = 55,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPress,
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          height: height,
          width: width ?? Get.width,
          decoration: BoxDecoration(
            color: AllColors.themeColor,
            borderRadius: BorderRadius.circular(16.0),
            boxShadow: [
              BoxShadow(
                color: AllColors.themeColor.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Center(
            child: Text(
              title,
              style: textStyle ??
                  AllStyles.titleTextStyle.copyWith(
                    color: AllColors.whiteColor,
                    fontSize: 16,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}