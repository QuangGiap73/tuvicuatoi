import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/home_layout_preference_store.dart';

class HomeLayoutPreferenceController extends AsyncNotifier<HomeLayoutVersion> {
  @override
  Future<HomeLayoutVersion> build() =>
      ref.read(homeLayoutPreferenceStoreProvider).read();

  Future<bool> select(HomeLayoutVersion version) async {
    final previous = state;
    state = AsyncData(version);
    try {
      await ref.read(homeLayoutPreferenceStoreProvider).write(version);
      return true;
    } catch (error, stackTrace) {
      state = previous.hasValue
          ? previous
          : AsyncError<HomeLayoutVersion>(error, stackTrace);
      return false;
    }
  }
}

final homeLayoutPreferenceProvider =
    AsyncNotifierProvider<HomeLayoutPreferenceController, HomeLayoutVersion>(
      HomeLayoutPreferenceController.new,
    );
