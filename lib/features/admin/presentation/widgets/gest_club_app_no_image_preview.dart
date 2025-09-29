import 'package:flutter/material.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';

Widget gestClubAppNoImagePreview(BuildContext context, {required String text}) {
  return Container(
    width: 150.0,
    height: 150.0,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(GestClubSizes.sixteen),
      border: Border.all(
        color: GestClubColors.disabled,
        style: BorderStyle.solid,
      ),
      color: Theme.of(context).colorScheme.primaryContainer,
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.image_outlined,
          size: GestClubSizes.fortyEight,
          color: GestClubColors.disabled,
        ),
        const SizedBox(height: GestClubSizes.eight),
        Text(
          text,
          style: GestClubTypography.body.copyWith(
            color: GestClubColors.disabled,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
