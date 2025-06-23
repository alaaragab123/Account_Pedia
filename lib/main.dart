// ignore_for_file: use_super_parameters

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pediaPOS/Data/Provider/Purchase_provider.dart';
import 'package:pediaPOS/Data/Provider/dealers_provider.dart';
import 'package:pediaPOS/Data/Provider/home_provider.dart';
import 'package:pediaPOS/Data/Provider/sales_provider.dart';
import 'package:pediaPOS/Data/Provider/user_provider.dart';
import 'package:pediaPOS/UI/edit_ofer_sales1/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'package:pediaPOS/anim.dart';
import 'package:pediaPOS/core/network/dio_helper/dio_helper.dart';
import 'package:pediaPOS/core/utils/network/cache_helper.dart';
import 'package:pediaPOS/route.dart';
import 'package:provider/provider.dart';

import 'UI/Dealers/view_models/get_location/get_location_cubit.dart';
import 'package:pediaPOS/UI/edit_sales/data/repo/edit_sales_repo_imp.dart' as EditSales;
import 'package:pediaPOS/UI/edit_ofer_sales1/data/repo/edit_sales_repo_imp.dart' as OfferSales;
import 'UI/edit_sales/presentation/view_models/edit_sales_cubit/edit_sales_cubit.dart';
import 'core/utils/bloc_observer.dart';
import 'core/utils/network/sqlite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();
  await CacheHelper.init();
  await DioHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => EditSalesCubit(EditSales.EditSalesRepoImp()),
        ),
        BlocProvider(
          create: (context) => OfferSalesCubit(OfferSales.EditSalesRepoImp()),
        ),
        BlocProvider(
          create: (context) => GetLocationCubit(),
        ),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SQLiteDbProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => SalesProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => UserProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => HomeProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => PurchaseProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => DealersProvider(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Account Pedia POS',
          theme: ThemeData(primarySwatch: Colors.blue, fontFamily: "alex"),
          home: SplashScreen(),
          onGenerateRoute: RouteGenerator.generateRoute,
        ),
      ),
    );
  }
}
