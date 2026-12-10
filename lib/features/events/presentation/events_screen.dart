import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Événements',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Color(0xFF111111), fontFamily: MuscFonts.text),
              ),
              SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_rounded, size: 64, color: Color(0xFFCCCCCC)),
                      SizedBox(height: 16),
                      Text(
                        'Les événements arrivent bientôt',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF555555), fontFamily: MuscFonts.text),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
