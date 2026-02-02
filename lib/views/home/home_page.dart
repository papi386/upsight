import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controller.dart';
import '../../models/processed_image.dart';
import 'gallery_page.dart';
import 'recognizer_screen.dart';
import 'enhancer_screen.dart';
import 'background_removal_screen.dart';
import 'visual_search_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Full-screen background image
      body: Stack(
        children: [
          // Background image (your GL4 archway / kids on bikes)
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/home_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Top text: "The world is not what it seems..."
          Positioned(
            top: 250,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'The world is not what it seems...',
                style: TextStyle(
                  fontFamily: 'RobotoMono', // ✅ Built-in, artistic, monospace
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFD32F2F), // 🔴 Deep red (like Stranger Things lightning)
                  letterSpacing: 0.8,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 0),
                      blurRadius: 6,
                      color: Color(0xFFD32F2F).withOpacity(0.7),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // App content (AppBar + Drawer + Body)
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
            drawer: Drawer(
              backgroundColor: Colors.black.withOpacity(0.95),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.8)),
                    child: Text(
                      'INSAT LAB', // ✅ Changed from HAWKINS
                      style: TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyanAccent,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  ListTile(
                    title: Text('Extract Text', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const RecognizerScreen()));
                    },
                  ),
                  ListTile(
                    title: Text('Enhance Image', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const EnhancerScreen()));
                    },
                  ),
                  ListTile(
                    title: Text('Remove Background', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const VisualSearchScreen()));//BackgroundRemovalScreen()));
                    },
                  ),
                  ListTile(
                    title: Text('Visual Search', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const VisualSearchScreen()));
                    },
                  ),
                  ListTile(
                    title: Text('Text Gallery', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GalleryPage(
                            type: TreatmentType.text,
                            title: 'Extracted Text',
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text('Enhanced Gallery', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GalleryPage(
                            type: TreatmentType.enhanced,
                            title: 'Enhanced Images',
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text('Background Gallery', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GalleryPage(
                            type: TreatmentType.background,
                            title: 'Background Removed',
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text('Full Gallery', style: TextStyle(color: Colors.white, fontFamily: 'RobotoMono')),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GalleryPage(
                            type: TreatmentType.original,
                            title: 'All Images',
                          ),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    title: Text('Logout', style: TextStyle(color: Colors.redAccent, fontFamily: 'RobotoMono', fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context);
                      Provider.of<AppController>(context, listen: false).logout();
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  ),
                ],
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt, size: 80, color: Colors.white70),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome to Upsight',
                    style: TextStyle(
                      fontFamily: 'RobotoMono',
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}