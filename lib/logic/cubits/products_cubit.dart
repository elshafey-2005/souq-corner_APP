// D:/graduationproject/lib/logic/cubits/products_cubit.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

abstract class ProductsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProductsInitial extends ProductsState {}
class ProductsLoading extends ProductsState {}
class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final List<String> favoriteIds;
  ProductsLoaded(this.products, this.favoriteIds);

  @override
  List<Object?> get props => [products, favoriteIds];
}
class ProductsError extends ProductsState {
  final String message;
  ProductsError(this.message);
  @override
  List<Object?> get props => [message];
}

class ProductsCubit extends Cubit<ProductsState> {
  final ProductRepository repository;

  StreamSubscription? _productsSubscription;
  StreamSubscription? _favoritesSubscription;

  List<Product> _apiProducts = [];
  List<Product> _userProducts = [];
  List<String> _favoriteIds = [];
  bool _isApiFetched = false;
  String? _lastUserId;

  ProductsCubit(this.repository) : super(ProductsInitial()) {
    _initPublicSync();
  }

  void _initPublicSync() {
    if (!_isApiFetched) {
      repository.getApiProducts().then((prods) {
        _apiProducts = prods;
        _isApiFetched = true;
        _emitLoaded();
      }).catchError((e) => _isApiFetched = false);
    }

    _productsSubscription?.cancel();
    _productsSubscription = repository.allUserProductsStream().listen((prods) {
      _userProducts = prods;
      _emitLoaded();
    });
  }

  Future<void> loadProducts(String? userId) async {
    // مزامنة المفضلات الشخصية لكل مستخدم
    if (userId != _lastUserId) {
      _lastUserId = userId;
      _favoritesSubscription?.cancel();
      if (userId != null) {
        _favoritesSubscription = repository.favoritesStream(userId).listen((favs) {
          _favoriteIds = favs;
          _emitLoaded();
        });
      } else {
        _favoriteIds = [];
        _emitLoaded();
      }
    }

    if (_apiProducts.isEmpty && _userProducts.isEmpty) {
      emit(ProductsLoading());
      Future.delayed(const Duration(milliseconds: 500), () {
        if (state is ProductsLoading) _emitLoaded();
      });
    } else {
      _emitLoaded();
    }
  }

  void _emitLoaded() {
    if (!isClosed) {
      emit(ProductsLoaded([..._userProducts, ..._apiProducts], _favoriteIds));
    }
  }

  Future<void> toggleFavorite(String userId, String productId) async {
    try {
      await repository.toggleFavorite(userId, productId);
    } catch (e) {
      emit(ProductsError('Error updating favorites'));
    }
  }

  Future<void> addProduct(Product product, String userId) async {
    try {
      await repository.addProduct(product, userId);
    } catch (e) {
      emit(ProductsError('Could not add item'));
    }
  }

  Future<void> updateProduct(Product product, String userId) async {
    try {
      await repository.updateProduct(product, userId);
    } catch (e) {
      emit(ProductsError('Could not update item'));
    }
  }

  Future<void> deleteProduct(String productId, String userId) async {
    try {
      await repository.deleteProduct(productId, userId);
    } catch (e) {
      emit(ProductsError('Could not delete item'));
    }
  }

  @override
  Future<void> close() {
    _productsSubscription?.cancel();
    _favoritesSubscription?.cancel();
    return super.close();
  }
}