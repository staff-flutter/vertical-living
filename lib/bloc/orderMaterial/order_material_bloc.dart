// order_material_bloc.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// STATE

class OrderMaterialState extends Equatable {
  final List<Map<String, dynamic>> materials;
  final Map<String, dynamic>? shop;
  final List<String> materialOptions;
  final List<String> unitOptions;

  const OrderMaterialState({
    this.materials = const [],
    this.shop,
    this.materialOptions = const [],
    this.unitOptions = const [],
  });

  OrderMaterialState copyWith({
    List<Map<String, dynamic>>? materials,
    Map<String, dynamic>? shop,
    List<String>? materialOptions,
    List<String>? unitOptions,
  }) {
    return OrderMaterialState(
      materials: materials ?? this.materials,
      shop: shop ?? this.shop,
      materialOptions: materialOptions ?? this.materialOptions,
      unitOptions: unitOptions ?? this.unitOptions,
    );
  }

  @override
  List<Object?> get props => [materials, shop, materialOptions, unitOptions];
}

// EVENTS
abstract class OrderMaterialEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class InitializeOrderMaterial extends OrderMaterialEvent {}

class AddMaterial extends OrderMaterialEvent {
  final String material;
  final String qty;
  final String unit;
  AddMaterial(this.material, this.qty, this.unit);

  @override
  List<Object?> get props => [material, qty, unit];
}

class DeleteMaterial extends OrderMaterialEvent {
  final int index;
  DeleteMaterial(this.index);

  @override
  List<Object?> get props => [index];
}

class UpdateShopDetails extends OrderMaterialEvent {
  final Map<String, dynamic> shop;
  UpdateShopDetails(this.shop);

  @override
  List<Object?> get props => [shop];
}

// order_material_bloc.dart (cont.)

class OrderMaterialBloc extends Bloc<OrderMaterialEvent, OrderMaterialState> {
  OrderMaterialBloc()
      : super(OrderMaterialState(
      materialOptions: [
        'Cement', 'Steel Rods', 'Bricks', 'Sand', 'Gravel',
        'Concrete Mix', 'Paint', 'Wood Planks', 'Tiles', 'Glass', 'Nails', 'Screws'
      ],
      unitOptions: [
        'nos','pieces','litre','kg','mm','cm','meter','feet','inch','sqft','sqmm','packet','roll','sheet','set','coil','pair'
      ],
      shop: {
        'shopName': '-',
        'contactPerson': '-',
        'phoneNumber': '-',
        'address': '-',
      }
  )) {
    on<InitializeOrderMaterial>((event, emit) {
      // Loads material/unit/shopping options, or fetches from API if needed.
      // For now static, but can add API loading.
      emit(state.copyWith());
    });

    on<AddMaterial>((event, emit) {
      final updated = List<Map<String, dynamic>>.from(state.materials)
        ..add({'material': event.material, 'quantity': event.qty, 'unit': event.unit});
      emit(state.copyWith(materials: updated));
    });

    on<DeleteMaterial>((event, emit) {
      final updated = List<Map<String, dynamic>>.from(state.materials)
        ..removeAt(event.index);
      emit(state.copyWith(materials: updated));
    });

    on<UpdateShopDetails>((event, emit) {
      emit(state.copyWith(shop: event.shop));
    });
  }
}
