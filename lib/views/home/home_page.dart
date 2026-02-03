import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:upsight/views/home/background_removal_screen.dart';
import '../../controllers/app_controller.dart';
import '../../models/processed_image.dart';
import 'profile_header.dart';
import 'activity_heatmap.dart';
import 'action_stats_grid.dart';
import 'gallery_page.dart';
import 'recognizer_screen.dart';
import 'enhancer_screen.dart';
import 'visual_search_screen.dart';
import 'activity_piechart.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Background image ──────────────────────────────────
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/home_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // ── Dark gradient overlay so text is always readable ──
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.75),
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.80),
                ],
              ),
            ),
          ),

          // ── Main scaffold (appBar + drawer + scrollable body) ─
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(
                'UPSIGHT',
                style: TextStyle(
                  fontFamily: 'RobotoMono',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              centerTitle: true,
              elevation: 0,
              leading: Builder(
                builder: (context) => IconButton(
                  icon: Icon(Icons.menu, color: Colors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),

            // ── Drawer ──────────────────────────────────────────
            drawer: Drawer(
              backgroundColor: Colors.black.withOpacity(0.95),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.8)),
                    child: Text(
                      'INSAT LAB',
                      style: TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyanAccent,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  _drawerTile(context, 'Extract Text', () => const RecognizerScreen()),
                  _drawerTile(context, 'Enhance Image', () => const EnhancerScreen()),
                  _drawerTile(context, 'Visual Search', () => const VisualSearchScreen()),
                  //_drawerTile(context, 'Background Removal', () => const BackgroundRemovalScreen()),
                  _drawerTile(context, 'Text Gallery', () => GalleryPage(type: TreatmentType.text, title: 'Extracted Text')),
                  _drawerTile(context, 'Enhanced Gallery', () => GalleryPage(type: TreatmentType.enhanced, title: 'Enhanced Images')),
                  //_drawerTile(context, 'Background Gallery', () => GalleryPage(type: TreatmentType.background, title: 'Background Removed')),
                  _drawerTile(context, 'Full Gallery', () => GalleryPage(type: TreatmentType.original, title: 'All Images')),
                  ListTile(
                    title: Text('Logout',
                        style: TextStyle(color: Colors.redAccent, fontFamily: 'RobotoMono', fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      Provider.of<AppController>(context, listen: false).logout();
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  ),
                ],
              ),
            ),

            // ── Body: profile + heatmap + stats cards ───────────
            body: Consumer<AppController>(
              builder: (context, ctrl, _) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // 1. Avatar + username + streak
                      const ProfileHeader(),

                      const SizedBox(height: 16),
                      const Divider(color: Colors.white12, indent: 24, endIndent: 24),
                      const SizedBox(height: 4),

                      // 2. GitHub-style activity heatmap
                      ActivityPieChart(stats: ctrl.stats),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white12, indent: 24, endIndent: 24),
                      const SizedBox(height: 12),

                      // 3. Action-count cards
                      ActionStatsGrid(stats: ctrl.stats),

                      const SizedBox(height: 32),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── helper: generic drawer tile ──────────────────────────────────────────
Widget _drawerTile(BuildContext context, String title, Widget Function() page) {
  return ListTile(
    title: Text(title, style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
    onTap: () {
      Navigator.pop(context);
      Navigator.push(context, MaterialPageRoute(builder: (_) => page()));
    },
  );
}
