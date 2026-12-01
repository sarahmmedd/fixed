import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../data/models/client_trip_model.dart';

import '../widgets/client_profile_header.dart';
import '../widgets/client_stats_card.dart';
import '../widgets/recent_trip_card.dart';

class ClientDetailsScreen extends StatelessWidget {
  final String name;
  final String email;
  final String imageUrl;
  final String joinDate;
  final String city;
  final int tripsCompleted;
  final String totalSpent;
  final List<ClientTripModel> trips;

  final VoidCallback? onEdit;

  const ClientDetailsScreen({
    super.key,
    required this.name,
    required this.email,
    this.imageUrl = '',
    this.joinDate = 'Not available',
    this.city = 'Not available',
    required this.tripsCompleted,
    required this.totalSpent,
    this.trips = const [],
    this.onEdit,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date not available';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatBudget(double budget) {
    return '${budget.toStringAsFixed(0)} EGP';
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFFFAF6);
    const darkColor = Color(0xFF302B20);
    const primaryColor = Color(0xFF776B1E);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back,
                      size: 23.sp,
                      color: darkColor,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Text(
                    'Client Details',
                    style: TextStyle(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: darkColor,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 5.h, 20.w, 25.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClientProfileHeader(
                      name: name,
                      email: email,
                      imageUrl: imageUrl,
                      joinDate: joinDate,
                      city: city,
                    ),

                    SizedBox(height: 22.h),

                    ClientStatsCard(
                      tripsCompleted: tripsCompleted,
                      totalSpent: totalSpent,
                    ),

                    SizedBox(height: 26.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Journeys',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: darkColor,
                          ),
                        ),

                        TextButton(
                          onPressed: null,
                          child: Text(
                            'All (${trips.length})',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 8.h),

                    if (trips.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 25.h),
                        child: Center(
                          child: Text(
                            'No trips found for this client.',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      )
                    else
                      ...trips.map((trip) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: RecentTripCard(
                            imageUrl: '',
                            title: trip.destinationName,
                            status: trip.status,
                            price: _formatBudget(trip.budget),
                            date: _formatDate(trip.tripDate ?? trip.createdAt),
                          ),
                        );
                      }),

                    SizedBox(height: 22.h),

                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        onPressed: onEdit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5DD76),
                          foregroundColor: primaryColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.info_outline, size: 20.sp),
                            SizedBox(width: 7.w),
                            Text(
                              'Edit Client Information',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 22.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
