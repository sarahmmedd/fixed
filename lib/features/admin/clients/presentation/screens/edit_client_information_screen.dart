import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/clients_cubit.dart';
import '../widgets/client_personal_info.dart';

class EditClientInformationScreen extends StatefulWidget {
  final String clientId;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String imageUrl;

  const EditClientInformationScreen({
    super.key,
    required this.clientId,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.imageUrl,
  });

  @override
  State<EditClientInformationScreen> createState() =>
      _EditClientInformationScreenState();
}

class _EditClientInformationScreenState
    extends State<EditClientInformationScreen> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController cityController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
    phoneController = TextEditingController(text: widget.phone);
    cityController = TextEditingController(text: widget.city);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> _saveClientInformation() async {
    final fullName = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (fullName.isEmpty) {
      _showMessage('Please enter the client full name.');
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await context.read<ClientsCubit>().updateClient(
        clientId: widget.clientId,
        fullName: fullName,
        phone: phone,
      );

      if (!mounted) return;

      _showMessage('Client information updated successfully.');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage('Failed to update client information: $e');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFFFAF6);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 15.h),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: isSaving
                            ? null
                            : () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Edit Client Information',
                        style: TextStyle(
                          fontSize: 21.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF302B20),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(18.w, 5.h, 18.w, 25.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'View and edit client personal details and contact information.',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                          ),
                        ),

                        SizedBox(height: 25.h),

                        Container(
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 42.r,
                                backgroundColor: const Color(0xFFF3EBDD),
                                child: Icon(
                                  Icons.person,
                                  size: 42.sp,
                                  color: Colors.grey,
                                ),
                              ),

                              SizedBox(width: 18.w),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.name,
                                      style: TextStyle(
                                        fontSize: 17.sp,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF302B20),
                                      ),
                                    ),

                                    SizedBox(height: 5.h),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 22.h),

                        ClientPersonalInfo(
                          nameController: nameController,
                          emailController: emailController,
                          phoneController: phoneController,
                          cityController: cityController,
                          onCityTap: () {},
                        ),

                        SizedBox(height: 25.h),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 18.h),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 345.w,
                        height: 80.h,
                        child: ElevatedButton(
                          onPressed: isSaving ? null : _saveClientInformation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF8D967),
                            foregroundColor: const Color(0xFF302B20),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                          ),
                          child: isSaving
                              ? const CircularProgressIndicator(
                                  color: Color(0xFF302B20),
                                )
                              : Text(
                                  'Save Changes',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      SizedBox(height: 12.h),

                      SizedBox(
                        width: 354.w,
                        height: 80.h,
                        child: SizedBox(
                          width: 345.w,
                          height: 80.h,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () {
                                    Navigator.pop(context);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(
                                0xffEBDEC7,
                              ), // لون الخلفية
                              foregroundColor: const Color(
                                0xff6B624F,
                              ), // لون الكتابة
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30.r),
                              ),
                            ),
                            child: Text(
                              'Cancel & Discard',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (isSaving)
              Positioned.fill(
                child: Container(color: Colors.black.withValues(alpha: 0.08)),
              ),
          ],
        ),
      ),
    );
  }
}
