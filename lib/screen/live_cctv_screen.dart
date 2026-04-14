import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';

class LiveCctvScreen extends StatelessWidget {
  final String streamUrl;
  const LiveCctvScreen({super.key, required this.streamUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Live CCTV",
          style: TextStyle(color: theme.colorScheme.onBackground),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: theme.colorScheme.onBackground),
      ),
      body: Stack(
        children: [
          // 🔹 Stream CCTV background gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [Colors.black87, Colors.black54]
                      : [Colors.grey.shade200, Colors.grey.shade400],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Card(
                    color: theme.cardColor,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Mjpeg(
                      stream: streamUrl,
                      isLive: true,
                      error: (context, error, stack) {
                        return Center(
                          child: Text(
                            "⚠️ Gagal memuat stream",
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontSize: 16,
                            ),
                          ),
                        );
                      },
                      timeout: const Duration(seconds: 5),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 🔹 Overlay Controls
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  context: context,
                  icon: Icons.refresh,
                  label: "Refresh",
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) =>
                            LiveCctvScreen(streamUrl: streamUrl),
                        transitionDuration: Duration.zero,
                      ),
                    );
                  },
                ),
                _buildControlButton(
                  context: context,
                  icon: Icons.fullscreen,
                  label: "Fullscreen",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FullscreenCctv(streamUrl: streamUrl),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Ink(
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: theme.colorScheme.onSurface.withOpacity(0.15),
          ),
          child: IconButton(
            icon: Icon(icon, color: theme.colorScheme.onBackground),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.onBackground,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

// 🔹 Fullscreen CCTV
class FullscreenCctv extends StatelessWidget {
  final String streamUrl;
  const FullscreenCctv({super.key, required this.streamUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: Mjpeg(
              stream: streamUrl,
              isLive: true,
              error: (context, error, stack) {
                return Center(
                  child: Text(
                    "⚠️ Gagal memuat stream",
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontSize: 16,
                    ),
                  ),
                );
              },
              timeout: const Duration(seconds: 5),
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor:
              theme.colorScheme.onBackground.withOpacity(0.3),
              onPressed: () => Navigator.pop(context),
              child: Icon(Icons.close, color: theme.colorScheme.background),
            ),
          ),
        ],
      ),
    );
  }
}
