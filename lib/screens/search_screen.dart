import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../providers/product_provider.dart';
import '../utils/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/category_list.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_grid.dart';

/// Search by name, filter by category and sort by price or rating.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late final ProductProvider _products;
  late final NavigationProvider _navigation;
  int _handledFocusRequests = 0;

  @override
  void initState() {
    super.initState();
    _products = context.read<ProductProvider>()..addListener(_syncText);
    _navigation = context.read<NavigationProvider>()..addListener(_syncFocus);
    _syncText();
    _syncFocus();
  }

  @override
  void dispose() {
    _products.removeListener(_syncText);
    _navigation.removeListener(_syncFocus);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Keeps the text field correct when filters are cleared elsewhere.
  void _syncText() {
    if (_controller.text != _products.query) {
      _controller.text = _products.query;
    }
  }

  void _syncFocus() {
    if (_navigation.searchFocusRequests == _handledFocusRequests) return;
    _handledFocusRequests = _navigation.searchFocusRequests;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: _body(provider),
    );
  }

  Widget _body(ProductProvider provider) {
    if (provider.products.isEmpty) {
      if (provider.status == LoadStatus.error) {
        return AppErrorWidget(
          message: provider.errorMessage ?? 'Please try again.',
          onRetry: provider.loadProducts,
        );
      }
      if (provider.status != LoadStatus.success) return const LoadingWidget();
    }

    final results = provider.filteredProducts;
    final side = Responsive.sidePadding(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 4, side, 14),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: provider.setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by product name',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: provider.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => provider.setQuery(''),
                      ),
                filled: true,
                fillColor: AppColors.surface,
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: CategoryList(
            categories: provider.categories,
            selectedSlug: provider.selectedCategory,
            onSelected: provider.selectCategory,
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side, vertical: 8),
            child: Row(
              children: [
                for (final option in SortOption.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(option.label),
                      selected: provider.sort == option,
                      onSelected: (_) => provider.setSort(option),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    results.length == 1
                        ? '1 product'
                        : '${results.length} products',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                TextButton.icon(
                  onPressed: provider.hasActiveFilters
                      ? provider.clearFilters
                      : null,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: const Text('Clear filters'),
                ),
              ],
            ),
          ),
        ),
        if (results.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matching products',
              message: 'Try a different name or category.',
              actionLabel: 'Clear filters',
              onAction: provider.clearFilters,
            ),
          )
        else
          SliverProductGrid(products: results, heroPrefix: 'search'),
      ],
    );
  }
}
