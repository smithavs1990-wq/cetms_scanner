import 'package:cetms_scanner/views/qr_sacnner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/dashboard.dart';
import '../controller/login_controller.dart';

import '../controller/logout.dart';
import '../resources/widgets/colors.dart';

class ScreenDashboard extends StatefulWidget {
  const ScreenDashboard({super.key});
  @override
  State<ScreenDashboard> createState() => _ScreenDashboardState();
}

class _ScreenDashboardState extends State<ScreenDashboard>
    with SingleTickerProviderStateMixin {
  final LoginController loginController = Get.put(LoginController());
  late TabController _tabController;
  bool isLoggingOut = false; // Track logout state

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Professional logout handler with confirmation and loading states
  Future<void> _handleLogout() async {
    // Capture safe references BEFORE async gap
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.logout_rounded,
                color: AppColour.archaeologyColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text('Confirm Logout'),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout from your account?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColour.archaeologyColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    if (!mounted) return;

    setState(() => isLoggingOut = true);

    // Show loader dialog (NO async gap here)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(
                    AppColour.archaeologyColor,
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Logging out...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      await AuthService.logout();

      if (!mounted) return;

      // Close loader dialog safely
      navigator.pop();

      // Navigate to login / root
      navigator.pushNamedAndRemoveUntil(
        '/login',
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      navigator.pop(); // close loader

      messenger.showSnackBar(
        SnackBar(
          content: const Text('Logout failed. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() => isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DashboardController controller = Get.put(DashboardController());
    final media = MediaQuery.of(context).size;
    final isLargeScreen = media.width > 600;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(media, isLargeScreen),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isLargeScreen ? media.width * 0.08 : media.width * 0.04,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: media.height * 0.02),
              _buildGradientCard(controller, media, isLargeScreen),
              SizedBox(height: media.height * 0.03),
              _buildScannerButton(media, isLargeScreen),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Size media, bool isLargeScreen) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColour.archaeologyColor,
      title: Text(
        'CeTMS Dashboard',
        style: TextStyle(
          color: AppColour.whiteColor,
          letterSpacing: 0.5,
          fontSize: isLargeScreen ? 24 : media.width * 0.045,
          fontWeight: FontWeight.w600,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {
            HapticFeedback.lightImpact();
            // Add your notification action here
          },
          splashRadius: 24,
          tooltip: 'Notifications',
        ),
        // ADDED: Account menu with logout option
        PopupMenuButton<String>(
          icon: const Icon(Icons.account_circle, color: Colors.white),
          tooltip: 'Account Menu',
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) {
            if (value == 'logout') {
              _handleLogout();
            } else if (value == 'profile') {
              // TODO: Add profile navigation
              HapticFeedback.lightImpact();
              // Navigator.push(context, MaterialPageRoute(builder: (context) => ProfilePage()));
            } else if (value == 'settings') {
              // TODO: Add settings navigation
              HapticFeedback.lightImpact();
              // Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage()));
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<String>(
              value: 'profile',
              child: Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    color: Colors.grey[700],
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Profile',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'settings',
              child: Row(
                children: [
                  Icon(
                    Icons.settings_outlined,
                    color: Colors.grey[700],
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Settings',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(
                    Icons.logout_rounded,
                    color: Colors.red[700],
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.red[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(width: media.width * 0.02),
      ],
    );
  }

  Widget _buildGradientCard(
      DashboardController controller, Size media, bool isLargeScreen) {
    DateTime now = DateTime.now();
    String formattedDate = DateFormat('EEEE, d MMM yyyy').format(now);
    String formattedTime = DateFormat('hh:mm a').format(now);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      shadowColor: AppColour.archaeologyColor.withValues(alpha: 0.3),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [AppColour.sandalColour, AppColour.archaeologyColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: EdgeInsets.all(
            isLargeScreen ? media.width * 0.05 : media.width * 0.04),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.museum_outlined,
                size: isLargeScreen ? 60 : 50,
                color: Colors.white,
              ),
            ),
            SizedBox(
                width: isLargeScreen ? media.width * 0.05 : media.width * 0.04),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.name,
                    style: TextStyle(
                      fontSize: isLargeScreen ? 24 : media.width * 0.055,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: media.height * 0.008),
                  _buildInfoRow(
                    Icons.business_outlined,
                    controller.office,
                    media,
                    isLargeScreen,
                  ),
                  SizedBox(height: media.height * 0.005),
                  _buildInfoRow(
                    Icons.badge_outlined,
                    controller.rolename,
                    media,
                    isLargeScreen,
                  ),
                  SizedBox(height: media.height * 0.008),
                  Wrap(
                    spacing: media.width * 0.02,
                    runSpacing: media.height * 0.005,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: isLargeScreen ? 16 : 14,
                            color: Colors.white70,
                          ),
                          SizedBox(width: media.width * 0.015),
                          Text(
                            formattedDate,
                            style: TextStyle(
                              fontSize:
                              isLargeScreen ? 14 : media.width * 0.035,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_outlined,
                            size: isLargeScreen ? 16 : 14,
                            color: Colors.white70,
                          ),
                          SizedBox(width: media.width * 0.015),
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize:
                              isLargeScreen ? 14 : media.width * 0.035,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerButton(Size media, bool isLargeScreen) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: AppColour.archaeologyColor.withValues(alpha: 0.2),
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          Get.to(() =>
              ScreenScannerPage()); // Replace with your actual route
          // Or use: Navigator.push(context, MaterialPageRoute(builder: (context) => ScreenScannerPage()));
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal:
            isLargeScreen ? media.width * 0.06 : media.width * 0.05,
            vertical: isLargeScreen
                ? media.height * 0.025
                : media.height * 0.02,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                AppColour.archaeologyColor,
                AppColour.archaeologyColor.withValues(alpha: 0.8),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(isLargeScreen ? 12 : 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: isLargeScreen ? 32 : 28,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: media.width * 0.04),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QR Code Scanner',
                      style: TextStyle(
                        fontSize: isLargeScreen ? 20 : media.width * 0.045,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: media.height * 0.004),
                    Text(
                      'Scan artifacts and documents',
                      style: TextStyle(
                        fontSize: isLargeScreen ? 14 : media.width * 0.035,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: media.width * 0.02),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: isLargeScreen ? 20 : 18,
                color: Colors.white70,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
      IconData icon, String text, Size media, bool isLargeScreen) {
    return Row(
      children: [
        Icon(
          icon,
          size: isLargeScreen ? 18 : 16,
          color: Colors.white70,
        ),
        SizedBox(width: media.width * 0.015),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: isLargeScreen ? 16 : media.width * 0.04,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}