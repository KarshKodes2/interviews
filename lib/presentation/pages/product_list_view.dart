import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:interview/domain/usecases/fetch_product_usecase.dart';
import 'package:interview/data/services/mock_api_service.dart';
import 'package:interview/presentation/widgets/product_item_widget.dart';
import 'package:interview/core/utils/utils.dart';
import 'package:interview/data/models/product_model.dart';
import 'package:interview/data/services/api_service.dart';

class ProductList extends StatefulWidget {
  const ProductList({super.key, required this.environment});
  final Environment environment;
  @override
  _ProductListState createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  List<Product> _products = [];
  bool _isLoading = true;
  String? _error = null;

  late final FetchProductUsecase _fetchProductUsecase = FetchProductUsecase(
    productService:
        widget.environment == Environment.development
            ? MockApiService()
            : ApiService(),
  );

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() async {
    try {
      final res = await _fetchProductUsecase();
      if (res.$2 == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${res.$1}')));
        }
        setState(() {
          _isLoading = false;
          _error = res.$1;
        });
        return;
      }
      setState(() {
        _error = null;
        _products = res.$2 ?? [];
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CupertinoActivityIndicator());
    } else if (_error != null) {
      return Center(child: Text('Error: $_error'));
    } else if (_products.isEmpty) {
      return const Center(child: Text('No products found.'));
    }
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return ProductTile(
          title: product.title,
          price: product.price,
          rating: product.rating,
        );
      },
    );
  }
}
