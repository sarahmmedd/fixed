import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pick_me/features/admin/destinations/logic/cubit/destinations_cubit.dart';
import 'package:pick_me/features/admin/destinations/logic/cubit/destinations_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

import 'package:pick_me/features/auth/logic/provider/auth_provider.dart';
import 'package:pick_me/features/auth/presentation/screens/login_screen.dart';

import '../../trip_request/logic/cubit/trip_request_cubit.dart';
import '../feedback_floating_button.dart';
import 'budget_screen.dart';

import '../../../feedback/presentation/screens/users_feedback_screen.dart';
import 'package:pick_me/features/feedback/presentation/screens/feedback_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color backgroundColor = Color(0xFFFFF8F4);
  static const Color yellowColor = Color(0xFFF8DB69);
  static const Color darkBrown = Color(0xFF302419);
  static const Color secondaryBrown = Color(0xFF716453);


  void selectDestination(
    BuildContext context,
    String destination,
    String destinationId,
  ) {
    context.read<TripRequestCubit>().setDestination(destination, destinationId);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BudgetScreen()),
    );
  }

  Future<void> logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          title: const Text(
            'Logout',
            style: TextStyle(color: darkBrown, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: secondaryBrown),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: secondaryBrown),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    try {
      await Supabase.instance.client.auth.signOut();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> openFeedbackForCompletedTrip(BuildContext context) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) return;

      final trip = await Supabase.instance.client
          .from('trips')
          .select('''
          id,
          trip_date,
          confirmed_at,
          completed_at,
          destinations(name, image_url)
        ''')
          .eq('user_id', user.id)
          .eq('status', 'Completed')
          .order('completed_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (!context.mounted) return;

      if (trip == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You can leave feedback after completing a trip.'),
          ),
        );
        return;
      }

      final destination = trip['destinations'] as Map<String, dynamic>?;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FeedbackScreen(
            tripId: trip['id'].toString(),
            destinationName:
                destination?['name']?.toString() ?? 'Unknown destination',
            imageUrl: destination?['image_url']?.toString() ?? '',
            tripDate:
                trip['trip_date']?.toString() ??
                trip['completed_at']?.toString() ??
                '',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    }
  }

  void openUsersFeedback(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UsersFeedbackScreen(
          onLeaveFeedback: () {
            openFeedbackForCompletedTrip(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Morning, ${authProvider.user?.userMetadata?['full_name']?.toString().trim()}! 👋',
                          style: const TextStyle(
                            color: darkBrown,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      CircleAvatar(
                        backgroundColor: yellowColor,
                        child: IconButton(
                          icon: const Icon(Icons.person, color: darkBrown),
                          onPressed: () {
                            Navigator.pushNamed(context, '/profile');
                          },
                        ),
                      ),

                      const SizedBox(width: 8),
                    ],
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'STEP 1 OF 3',
                    style: TextStyle(
                      color: secondaryBrown,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Set Your Destination',
                    style: TextStyle(
                      color: darkBrown,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Where would you like to go?',
                    style: TextStyle(color: secondaryBrown, fontSize: 15),
                  ),

                  const SizedBox(height: 22),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: const LinearProgressIndicator(
                      value: 0.34,
                      minHeight: 7,
                      backgroundColor: Color(0xFFEBDCC8),
                      valueColor: AlwaysStoppedAnimation(yellowColor),
                    ),
                  ),

                  const SizedBox(height: 28),

                  BlocBuilder<DestinationsCubit, DestinationsState>(
                    builder: (context, state) {
                      if (state.isLoading && state.destinations.isEmpty) {
                        return const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()));
                      }
                      if (state.errorMessage != null && state.destinations.isEmpty) {
                        return Padding(padding: const EdgeInsets.all(16), child: Text('Could not load destinations: ${state.errorMessage}', style: const TextStyle(color: secondaryBrown)));
                      }
                      final available = state.destinations;
                      if (available.isEmpty) return const Padding(padding: EdgeInsets.all(20), child: Text('No destinations available right now.'));
                      return Column(children: available.map((destination) => Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: DestinationCard(
                          name: destination.name,
                          subtitle: destination.description,
                          image: destination.image,
                          onTap: () => selectDestination(context, destination.name, destination.id),
                        ),
                      )).toList());
                    },
                  ),
                ],
              ),
            ),

            // Fixed Feedback Floating Action Button.
            Positioned(
              right: 20,
              bottom: 20,
              child: FeedbackFloatingButton(
                onPressed: () {
                  openUsersFeedback(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DestinationCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String image;
  final VoidCallback onTap;

  const DestinationCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 175,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.10),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFEBDCC8),
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      size: 40,
                      color: Color(0xFF685744),
                    ),
                  );
                },
              ),

              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                  ),
                ),
              ),

              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),

              const Positioned(
                right: 18,
                top: 18,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFFF8D967),
                  child: Icon(
                    Icons.arrow_forward,
                    color: Color(0xFF302318),
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
