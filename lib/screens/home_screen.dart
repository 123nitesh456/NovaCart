import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/navigation_provider.dart';
import '../providers/product_provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../utils/shop_actions.dart';
import '../widgets/category_list.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid.dart';
import '../widgets/promo_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<ProductProvider>();
    final succeeded = await provider.loadProducts();
    if (!succeeded && messenger.mounted) {
      showAppSnackBar(
        messenger,
        provider.errorMessage ?? 'Could not refresh products.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _Header(),
            Expanded(child: _body(context, provider)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, ProductProvider provider) {
    final products = provider.products;

    if (products.isEmpty) {
      return switch (provider.status) {
        LoadStatus.initial || LoadStatus.loading => const LoadingWidget(),
        LoadStatus.error => AppErrorWidget(
            message: provider.errorMessage ?? 'Please try again.',
            onRetry: provider.loadProducts,
          ),
        LoadStatus.success => EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No products yet',
            message: 'The store is empty right now.',
            actionLabel: 'Reload',
            onAction: provider.loadProducts,
          ),
      };
    }

    final navigation = context.read<NavigationProvider>();
    final side = Responsive.sidePadding(context);

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 4, side, 0),
              child: PromoBanner(
                onShopNow: () {
                  provider.clearFilters();
                  navigation.openSearch();
                },
              ),
            ),
          ),
          const _SectionTitle('Categories'),
          SliverToBoxAdapter(
            child: CategoryList(
              categories: provider.categories,
              selectedSlug: null,
              onSelected: (slug) {
                provider.showCategory(slug);
                navigation.openSearch();
              },
            ),
          ),
          const _SectionTitle('Featured products'),
          SliverToBoxAdapter(
            child: _FeaturedList(products: provider.featuredProducts),
          ),
          const _SectionTitle('All products'),
          SliverProductGrid(products: products, heroPrefix: 'home'),
        ],
      ),
    );
  }
}

/// Brand, greeting and a search bar that opens the Search tab.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final side = Responsive.sidePadding(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(side, 12, side, 12),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppConstants.appName, style: textTheme.titleLarge),
                    Text(
                      '${greetingFor(DateTime.now())}, happy shopping!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () =>
                  context.read<NavigationProvider>().openSearch(focus: true),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.primary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Search products',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    Icon(Icons.tune_rounded, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final side = Responsive.sidePadding(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 22, side, 12),
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}

class _FeaturedList extends StatelessWidget {
  const _FeaturedList({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Responsive.productCardHeight(context) + 16,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(
          Responsive.sidePadding(context),
          0,
          Responsive.sidePadding(context),
          16,
        ),
        itemCount: products.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final product = products[index];
          return SizedBox(
            width: 175,
            child: ProductCard(
              key: ValueKey(product.id),
              product: product,
              heroTag: 'featured-${product.id}',
            ),
          );
        },
      ),
    );
  }
}
