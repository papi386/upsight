import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.midnightBlue,
      body: Stack(
        children: [
          // Background image (your archway)
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/intro.png'),
                fit: BoxFit.cover,
              ),
              color: AppTheme.shadowBlack,
            ),
          ),

          // Dark fog overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  AppTheme.midnightBlue.withOpacity(0.95),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // "Enter the other side" — magenta glow
                Text(
                  'Enter the other side',
                  style: AppTheme.heading.copyWith(
                    fontSize: 32,
                    color: AppTheme.neonMagenta,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 0),
                        blurRadius: 15,
                        color: AppTheme.neonMagenta.withOpacity(0.6),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // ENTER button — anomaly red
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.anomalyRed,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                    shadowColor: AppTheme.anomalyRed.withOpacity(0.5),
                    side: BorderSide.none,
                  ),
                  child: Text(
                    'ENTER',
                    style: AppTheme.heading.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.08,
                    ),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
