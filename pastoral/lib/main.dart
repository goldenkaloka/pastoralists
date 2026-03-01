import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/core/constants/supabase_constants.dart';
import 'package:pastoral/core/utils/app_router.dart';
import 'package:pastoral/core/utils/app_theme.dart';
import 'package:pastoral/injection_container.dart' as di;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pastoral/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:pastoral/features/livestock/presentation/bloc/livestock_bloc.dart';
import 'package:pastoral/features/market/presentation/bloc/market_bloc.dart';
import 'package:pastoral/features/delivery/presentation/bloc/delivery_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  await di.init();
  runApp(const PastoralsApp());
}

class PastoralsApp extends StatelessWidget {
  const PastoralsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<AuthBloc>()),
        BlocProvider(create: (_) => di.sl<LivestockBloc>()),
        BlocProvider(create: (_) => di.sl<MarketBloc>()),
        BlocProvider(create: (_) => di.sl<DeliveryBloc>()),
      ],
      child: MaterialApp.router(
        title: 'Pastorers',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
