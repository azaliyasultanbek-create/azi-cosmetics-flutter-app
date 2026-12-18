import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../providers/profile_provider.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../utils/formatters.dart';
import '../widgets/badge_buttons.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

/// Screen A - catalog. Shows the 3 REST states, search, category chips,
/// pull-to-refresh and the live cart / favorites badges.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    final error = await context.read<ProductProvider>().refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not refresh: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // watch: this screen must repaint whenever the product feed changes.
    final products = context.watch<ProductProvider>();
    final userName = context.select<ProfileProvider, String>(
      (profile) => profile.displayName,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AZI Cosmetics',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        actions: [
          const FavoritesBadgeButton(),
          const CartBadgeButton(),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context, userName)),
            SliverToBoxAdapter(child: _buildChips(context, products)),
            ..._buildContent(context, products),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String userName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, $userName!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            // read in a callback; the provider debounces the filter (400 ms).
            onChanged: (text) =>
                context.read<ProductProvider>().onSearchChanged(text),
            decoration: InputDecoration(
              hintText: 'Search products',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChips(BuildContext context, ProductProvider products) {
    final categories = <String>['all', ...kCategories];
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final slug = categories[index];
          return ChoiceChip(
            label: Text(slug == 'all' ? 'All' : prettyCategory(slug)),
            selected: products.category == slug,
            onSelected: (_) =>
                context.read<ProductProvider>().selectCategory(slug),
          );
        },
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, ProductProvider products) {
    switch (products.status) {
      // 1) Loading spinner
      case LoadStatus.loading:
        return const [
          SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
        ];

      // 3) Error + Retry button
      case LoadStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorView(
              message: products.errorMessage,
              onRetry: () => context.read<ProductProvider>().fetchProducts(),
            ),
          ),
        ];

      // 2) Success feed
      case LoadStatus.success:
        final visible = products.visibleProducts;
        if (visible.isEmpty) {
          return const [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: Icons.search_off,
                message: 'No products match your search',
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            // Column count depends on the real width -> works on small
            // phones (2 columns) and on tablets (up to 6).
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    (constraints.crossAxisExtent / 190).floor().clamp(2, 6);
                return SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns.toInt(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    mainAxisExtent: 290,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final product = visible[index];
                    return ProductCard(
                      product: product,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.product(product.id),
                        arguments: product,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ];
    }
  }
}
