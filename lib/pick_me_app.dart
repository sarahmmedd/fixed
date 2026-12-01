import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Admin
import 'package:pick_me/features/admin/home_admin.dart';
import 'package:pick_me/features/admin/admin_main_screen.dart';
import 'package:pick_me/features/admin/profile/admin_profile.dart';
import 'package:pick_me/features/admin/dashboard/presentation/screens/admin_dashboard_screen.dart';

import 'package:pick_me/features/admin/destinations/logic/cubit/destinations_cubit.dart';
import 'package:pick_me/features/admin/destinations/presentation/screens/destinations_screen.dart';
import 'package:pick_me/features/admin/destinations/presentation/screens/destination_form_screen.dart';
import 'package:pick_me/features/admin/places/logic/cubit/places_cubit.dart';

import 'package:pick_me/features/admin/categories/data/repos/categories_repo.dart';
import 'package:pick_me/features/admin/categories/logic/cubit/categories_cubit.dart';

// Clients
import 'package:pick_me/features/admin/clients/logic/clients_cubit.dart';
import 'package:pick_me/features/admin/clients/data/repos/clients_repo.dart';

// Auth
import 'package:pick_me/features/auth/logic/provider/auth_provider.dart';
import 'package:pick_me/features/auth/presentation/screens/forget_password.dart';
import 'package:pick_me/features/auth/presentation/screens/login_screen.dart';
import 'package:pick_me/features/auth/presentation/screens/register_Screen.dart';
import 'package:pick_me/features/auth/presentation/screens/splash_screen.dart';

// Home
import 'package:pick_me/features/home/presentation/screens/home_screen.dart';
import 'package:pick_me/features/home/trip_request/logic/cubit/trip_request_cubit.dart';

// Profile
import 'package:pick_me/features/profile/presentation/screens/edit_profile.dart';
import 'package:pick_me/features/profile/presentation/screens/profile_screen.dart';

// Trip History
import 'package:pick_me/features/trip_history/presentation/screens/trip_history_screen.dart';

// Trip Planning
import 'package:pick_me/features/trip_planning/data/repos/place_repo.dart';
import 'package:pick_me/features/trip_planning/logic/cubit/trip_planning_cubit.dart';
import 'package:pick_me/features/trip_planning/logic/planner_service.dart';

class PickMeApp extends StatelessWidget {
  const PickMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (context) => AuthProvider()),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => TripRequestCubit()),

            BlocProvider(
              create: (context) => CategoriesCubit(
                repository: CategoriesRepository(
                  supabase: Supabase.instance.client,
                ),
              ),
            ),

            BlocProvider(
              create: (context) => PlannerCubit(
                placeRepository: PlaceRepository(
                  supabase: Supabase.instance.client,
                ),
                plannerService: PlannerService(),
              ),
            ),

            BlocProvider(create: (context) => DestinationsCubit()),
            BlocProvider(create: (context) => PlacesCubit()),

            BlocProvider(
              create: (context) => ClientsCubit(
                clientsRepo: ClientsRepo(Supabase.instance.client),
              )..getClients(),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: SplashScreen(),
            routes: {
              '/login': (context) => LoginScreen(),
              '/register': (context) => RegisterScreen(),
              '/home': (context) => const HomeScreen(),
              '/admin': (context) => HomeAdmin(),
              '/profile': (context) => const ProfileScreen(),
              '/admin_profile': (context) => const AdminProfile(),
              '/edit_profile': (context) => EditProfile(),
              '/trip_history': (context) => TripHistory(),
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/admin_main': (context) => const AdminMainScreen(),

              '/admin_dashboard': (context) {
                return AdminDashboardScreen(
                  onNavigate: (index) {
                    if (index == 1) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DestinationsScreen(),
                        ),
                      );
                    } else if (index == 2) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DestinationFormScreen(),
                        ),
                      );
                    }
                  },
                );
              },
            },
          ),
        ),
      ),
    );
  }
}
