import 'package:flutter/material.dart';

import '../data/hadith_db.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

/// Opens the database (extracting + indexing on first launch) while showing a
/// branded splash. Once ready, replaces itself with the home screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _status = 'Preparing authentic narrations…';
  bool _failed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      setState(() => _status = 'Preparing authentic narrations…');
      // Warm up the DB. First run extracts + builds FTS index (~5-15s).
      await HadithDb.instance.db;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      setState(() {
        _failed = true;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.accent, width: 2),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'ﷺ',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 54,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Hadiths World',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Encyclopedia of Prophetic Traditions',
                style: TextStyle(color: AppColors.accentSoft, fontSize: 14),
              ),
              const SizedBox(height: 40),
              if (_failed) ...[
                const Icon(Icons.error_outline, color: Colors.white70, size: 32),
                const SizedBox(height: 8),
                Text(
                  'Something went wrong preparing the database.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.85)),
                ),
                const SizedBox(height: 6),
                if (_error != null)
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _failed = false);
                    _bootstrap();
                  },
                  child: const Text('Retry'),
                ),
              ] else ...[
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
