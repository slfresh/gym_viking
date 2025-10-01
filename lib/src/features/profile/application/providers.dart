import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/features/profile/application/profile_controller.dart';

final profileControllerProvider =
    AutoDisposeAsyncNotifierProvider<ProfileController, ProfileState>(
      ProfileController.new,
    );
