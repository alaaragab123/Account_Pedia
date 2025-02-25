import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pediaPOS/UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/core/utils/shared_widgets/custom_drop_down.dart';
import 'package:skeletonizer/skeletonizer.dart';

class StoresDropDown extends StatefulWidget {
  const StoresDropDown({super.key});

  @override
  State<StatefulWidget> createState() => Stores();
}

class Stores extends State<StoresDropDown> {
  @override
  void initState() {
    super.initState();
    context.read<EditSalesCubit>().getStores();
  }

  final List<String> items = [
    'المخزن الرئيسي',
    'المحل',
  ];
  String? selectedValue;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EditSalesCubit, EditSalesState>(
      buildWhen: (previous, current) =>
          current is GetStoresLoading ||
          current is GetStoresSuccess ||
          current is GetStoresFailure,
      builder: (context, state) {
        if (state is GetStoresSuccess) {
          final storesNames =
              state.storesList.map((city) => city.storeName ?? '').toList();
          final stores = state.storesList;
          return  CustomDropdown(
              items: storesNames,
              onChanged: (value) {
                final selectedStore = stores.firstWhere(
                  (city) => city.storeName == value,
                );
                context.read<EditSalesCubit>().branchId =
                    selectedStore.storeID!;
              },
              hint: 'اختر الفرع');
        } else if (state is GetStoresLoading) {
          return Skeletonizer(
              child: CustomDropdown(
                  items: items, onChanged: (value) {}, hint: 'اختر القسم'));
        } else if (state is GetStoresFailure) {
          return Text(state.errorMessage);
        } else {
          return SizedBox.shrink();
        }
      },
    );
  }
}
