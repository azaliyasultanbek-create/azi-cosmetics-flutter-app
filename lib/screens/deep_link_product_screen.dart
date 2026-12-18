import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../widgets/state_views.dart';
import 'product_detail_screen.dart';

/// Opened by `narxoz://store/product/<id>`: we only know the id, so the
/// product is looked up (memory or REST) and then shown by the detail screen.
class DeepLinkProductScreen extends StatefulWidget {
  const DeepLinkProductScreen({super.key, required this.productId});

  final int productId;

  @override
  State<DeepLinkProductScreen> createState() => _DeepLinkProductScreenState();
}

class _DeepLinkProductScreenState extends State<DeepLinkProductScreen> {
  late Future<Product> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Product> _load() =>
      context.read<ProductProvider>().getProductById(widget.productId);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ProductDetailScreen(product: snapshot.data!);
        }

        final error = snapshot.error;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Product'),
            actions: [
              IconButton(
                tooltip: 'Home',
                icon: const Icon(Icons.home_outlined),
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.home,
                  (route) => false,
                ),
              ),
            ],
          ),
          body: error == null
              ? const LoadingView()
              : ErrorView(
                  title: 'Could not load product',
                  message: error is ApiException
                      ? error.message
                      : 'Product not found.',
                  onRetry: () => setState(() => _future = _load()),
                ),
        );
      },
    );
  }
}
