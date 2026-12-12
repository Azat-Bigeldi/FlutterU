import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/shop_database.dart';
import '../../models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final ShopDatabase? database;

  CartBloc({this.database, List<Product> initialItems = const []})
    : super(CartState(items: initialItems)) {
    on<AddProductEvent>(_onAddProduct);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>(_onClearCart);
  }

  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    database?.saveCart(change.nextState.items);
  }

  void _onAddProduct(AddProductEvent event, Emitter<CartState> emit) {
    if (state.contains(event.product.id)) return;
    emit(CartState(items: [...state.items, event.product]));
  }

  void _onRemoveProduct(RemoveProductEvent event, Emitter<CartState> emit) {
    emit(
      CartState(
        items: state.items.where((p) => p.id != event.productId).toList(),
      ),
    );
  }

  void _onClearCart(ClearCartEvent event, Emitter<CartState> emit) {
    emit(CartState());
  }
}
