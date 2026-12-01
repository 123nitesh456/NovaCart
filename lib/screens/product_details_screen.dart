import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../utils/shop_actions.dart';
import '../widgets/favourite_button.dart';
import '../widgets/price_summary.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_selector.dart';
import '../widgets/rating_badge.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  final Product product;
  final String heroTag;

  static Route<void> route(Product product, String heroTag) =>
      MaterialPageRoute<void>(
        builder: (_) =>
            ProductDetailsScreen(product: product, heroTag: heroTag),
      );

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  Product get _product => widget.product;

  @override
  Widget build(BuildContext context) {
    final inCart = context.select<CartProvider, int>(
      (cart) => cart.quantityOf(_product.id),
    );
    final available = CartProvider.maxQuantityFor(_product) - inCart;
    final quantity = math.max(1, math.min(_quantity, available));
    final side = Responsive.sidePadding(context);
    final isWide = MediaQuery.sizeOf(context).width >= 800;
    final gallery = _Gallery(images: _product.gallery, heroTag: widget.heroTag);
    final info = _ProductInfo(product: _product);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
          FavouriteButton(product: _product),
          const _CartShortcut(),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(side, 4, side, 24),
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: gallery),
                  const SizedBox(width: 24),
                  Expanded(child: info),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [gallery, const SizedBox(height: 20), info],
              ),
      ),
      bottomNavigationBar: ColoredBox(
        color: AppColors.surface,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 12, side, 12),
            child: Row(
              children: [
                QuantitySelector(
                  quantity: quantity,
                  onDecrease: quantity > 1
                      ? () => setState(() => _quantity = quantity - 1)
                      : null,
                  onIncrease: quantity < available
                      ? () => setState(() => _quantity = quantity + 1)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: available > 0
                        ? () {
                            addToCartWithFeedback(context, _product, quantity);
                            setState(() => _quantity = 1);
                          }
                        : null,
                    child: Text(
                      !_product.inStock
                          ? 'Out of stock'
                          : available > 0
                              ? 'Add to Cart'
                              : 'Limit reached',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the cart tab from the details screen.
class _CartShortcut extends StatelessWidget {
  const _CartShortcut();

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartProvider, int>((cart) => cart.itemCount);
    return IconButton(
      tooltip: 'Open cart',
      onPressed: () {
        context.read<NavigationProvider>().goTo(AppTab.cart);
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}

/// Swipeable images with tappable thumbnails.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.images, required this.heroTag});

  final List<String> images;
  final String heroTag;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showPage(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final height = math.min(380.0, MediaQuery.sizeOf(context).height * 0.45);

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: SizedBox(
            height: math.max(220.0, height),
            child: PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final image = ProductImage(url: images[index], padding: 20);
                return index == 0
                    ? Hero(tag: widget.heroTag, child: image)
                    : image;
              },
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) => Semantics(
                button: true,
                label: 'Show image ${index + 1}',
                child: GestureDetector(
                  onTap: () => _showPage(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 64,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        width: 2,
                        color: index == _page
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ProductImage(url: images[index], padding: 2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted =
        textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary);
    final availabilityColor = !product.inStock
        ? AppColors.danger
        : product.availabilityLabel == 'Low Stock'
            ? AppColors.warning
            : AppColors.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.brand.isNotEmpty)
          Text(product.brand, style: muted),
        Text(product.title, style: textTheme.headlineSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              formatCents(product.priceCents),
              style:
                  textTheme.headlineSmall?.copyWith(color: AppColors.primary),
            ),
            RatingBadge(rating: product.rating),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(product.categoryLabel, AppColors.primary),
            _Tag(product.availabilityLabel, availabilityColor),
            if (product.inStock)
              _Tag('${product.stock} available', AppColors.textSecondary),
          ],
        ),
        const SizedBox(height: 20),
        Text('Description', style: textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(product.description, style: muted),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            children: [
              _InfoRow(
                Icons.local_shipping_outlined,
                product.shippingInformation,
              ),
              _InfoRow(
                Icons.verified_user_outlined,
                product.warrantyInformation,
              ),
              _InfoRow(Icons.assignment_return_outlined, product.returnPolicy),
            ],
          ),
        ),
        if (product.reviews.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Customer reviews', style: textTheme.titleMedium),
          for (final review in product.reviews)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review.reviewerName,
                            style: textTheme.titleSmall,
                          ),
                        ),
                        RatingBadge(rating: review.rating.toDouble()),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(review.comment, style: muted),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
