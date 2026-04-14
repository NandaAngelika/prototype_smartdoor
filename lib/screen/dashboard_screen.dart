import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:line_icons/line_icons.dart';
import 'package:google_fonts/google_fonts.dart';

import '../provider/auth_provider.dart';
import 'profile_screen.dart';
import 'door_access_screen.dart';
import 'access_log_screen.dart';
import 'alarm_screen.dart';
import 'pengaturan_sistem.dart';

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final name = auth.username ?? "User";
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface, // menyesuaikan tema
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==== HEADER PROFILE ====
              InkWell(
                onTap: () {
                  if (auth.id != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(userId: auth.id!),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User ID tidak ditemukan')),
                    );
                  }
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: isDark
                          ? Colors.blueGrey.shade800
                          : Colors.blue.shade100,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: isDark
                            ? Colors.blue.shade300
                            : Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, $name 👋',
                            style: GoogleFonts.poppins(
                              color: theme.colorScheme.onSurface,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Smart Door User',
                            style: GoogleFonts.poppins(
                              color: theme.textTheme.bodySmall?.color
                                  ?.withOpacity(0.7),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        color: theme.iconTheme.color?.withOpacity(0.7)),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ==== MENU GRID ====
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 18,
                  children: [
                    _menuCard(
                        context,
                        LineIcons.doorClosed,
                        'Door Access',
                            () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => DoorAccessScreen()))),
                    _menuCard(
                        context,
                        LineIcons.bell,
                        'Alarm',
                            () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => AlarmScreen()))),
                    _menuCard(
                        context,
                        LineIcons.eye,
                        'Monitoring Access',
                            () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => AccessLogScreen()))),
                    _menuCard(
                        context,
                        LineIcons.cog,
                        'Settings',
                            () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PengaturanSistem()))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Card dengan efek kaca adaptif ke tema
  Widget _menuCard(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [
                  Colors.blueGrey.shade900.withOpacity(0.6),
                  Colors.blueGrey.shade800.withOpacity(0.4),
                ]
                    : [
                  Colors.white.withOpacity(0.7),
                  Colors.blue.shade100.withOpacity(0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.6),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withOpacity(0.4)
                      : Colors.black12,
                  blurRadius: 8,
                  offset: const Offset(3, 6),
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon,
                      size: 52,
                      color: isDark
                          ? Colors.blue.shade300
                          : Colors.blue.shade800),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: isDark
                          ? Colors.white
                          : Colors.blue.shade900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
