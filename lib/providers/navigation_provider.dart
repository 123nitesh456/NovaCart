import 'package:flutter/foundation.dart';

/// Bottom navigation destinations, in display order.
enum AppTab { home, search, favourites, cart }

/// Lets any screen switch the selected bottom navigation tab.
class NavigationProvider extends ChangeNotifier {
  AppTab _tab = AppTab.home;
  int _searchFocusRequests = 0;

  AppTab get tab => _tab;

  /// Increases each time the search field should take keyboard focus.
  int get searchFocusRequests => _searchFocusRequests;

  void goTo(AppTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  void openSearch({bool focus = false}) {
    _tab = AppTab.search;
    if (focus) _searchFocusRequests++;
    notifyListeners();
  }
}
