// Drawer code with logout at absolute bottom
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../services/user_service.dart';
import '../../../theme/colors.dart';
import '../controller/home_controller.dart';

Widget buildDrawer(BuildContext context) {
  final userServive = Get.find<UserService>();
  return Drawer(
    width: MediaQuery.of(context).size.width * 0.75,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
    ),
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue, Colors.lightBlue, Colors.white],
          stops: [0.0, 0.3, 0.3],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Drawer Header
          Container(
            height: 200,
            padding: const EdgeInsets.only(top: 50, bottom: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child:
                        userServive.studentUser?.profilePicture != null
                            ? ClipOval(
                              child: Image.memory(
                                base64.decode(
                                  userServive.studentUser?.profilePicture ?? '',
                                ),
                                fit: BoxFit.cover,
                              ),
                            )
                            : Icon(
                              Icons.person,
                              size: 30,
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.5,
                              ),
                            ),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Welcome User!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  userServive.currentUser?.email ?? 'No Email',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),

          // Drawer Items (takes available space)
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(top: 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        buildDrawerItem(
                          icon: Icons.home,
                          title: 'Type Feedback',
                          onTap: () {
                            Navigator.pop(context);
                            Get.toNamed(AppRoutes.feedbackScreen);
                          },
                        ),
                        buildDrawerItem(
                          icon: Icons.person,
                          title: 'View Feedback',
                          onTap: () {
                            Navigator.pop(context);
                            Get.toNamed(AppRoutes.viewFeedbackScreen);
                          },
                        ),
                        buildDrawerItem(
                          icon: Icons.account_circle,
                          title: 'Profile Settings',
                          onTap: () {
                            Get.toNamed(AppRoutes.profileScreen);
                          },
                        ),
                      ],
                    ),
                  ),

                  // Logout Button at absolute bottom
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Divider(height: 1, thickness: 1),
                        const SizedBox(height: 20),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                            ),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.logout,
                              color: Colors.red.shade600,
                            ),
                            title: Text(
                              'Logout',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.red.shade600,
                              ),
                            ),
                            onTap: _showLogoutDialog,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Version 1.0.0',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildDrawerItem({
  required IconData icon,
  required String title,
  required VoidCallback onTap,
}) {
  return ListTile(
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Colors.blue, size: 20),
    ),
    title: Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
    ),
    trailing: Icon(
      Icons.arrow_forward_ios,
      size: 14,
      color: Colors.grey.shade400,
    ),
    onTap: onTap,
  );
}

void _showLogoutDialog() {
  Get.dialog(
    AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.logout, color: Colors.red),
          SizedBox(width: 10),
          Text('Logout'),
        ],
      ),
      content: const Text('Are you sure you want to logout?'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            Get.back();
            _performLogout();
          },
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}

void _performLogout() {
  final homeController = Get.find<HomeController>();
  homeController.logout();
}
