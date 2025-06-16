import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

extension GestClubAppExtension on BuildContext {
  GetIt get getIt => GetIt.instance;

  GoRouter get router => GoRouter.of(this);
}
