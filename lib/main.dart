import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'package:akeray_owners/features/auth/presentation/provider/auth_provider.dart';
import 'package:akeray_owners/features/auth/presentation/screen/splash_screen.dart';
import 'package:akeray_owners/features/dashboard/presentation/provider/dashboard_provider.dart';
import 'package:akeray_owners/features/properties/presentation/provider/property_provider.dart';
import 'package:akeray_owners/features/tenants/presentation/provider/tenant_provider.dart';
import 'package:akeray_owners/features/leases/presentation/provider/lease_provider.dart';
import 'package:akeray_owners/features/payments/presentation/provider/payment_provider.dart';
import 'package:akeray_owners/features/requests/presentation/provider/request_provider.dart';
import 'package:akeray_owners/features/notifications/presentation/provider/notification_provider.dart';
import 'package:akeray_owners/features/users/presentation/provider/user_management_provider.dart';
import 'package:akeray_owners/features/billings/presentation/provider/billing_provider.dart';
import 'package:akeray_owners/features/sales/presentation/provider/sale_provider.dart';
import 'package:akeray_owners/features/parking_lots/presentation/provider/parking_lot_provider.dart';
import 'package:akeray_owners/features/parking_activities/presentation/provider/parking_activity_provider.dart';
import 'package:akeray_owners/features/settings/presentation/provider/settings_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()),
        ChangeNotifierProvider(create: (_) => TenantProvider()),
        ChangeNotifierProvider(create: (_) => LeaseProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => UserManagementProvider()),
        ChangeNotifierProvider(create: (_) => BillingProvider()),
        ChangeNotifierProvider(create: (_) => SaleProvider()),
        ChangeNotifierProvider(create: (_) => ParkingLotProvider()),
        ChangeNotifierProvider(create: (_) => ParkingActivityProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const AkerayOwnersApp(),
    ),
  );
}

class AkerayOwnersApp extends StatelessWidget {
  const AkerayOwnersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'Akeray Owner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const SplashScreen(),
        );
      },
    );
  }
}
