import 'package:flutter/material.dart';
import 'screens/download_screen.dart';

void main() {
  runApp(const MaterialApp(
    home: Scaffold(
      body: DownloadScreen(
        projectData: {
          'name': 'Debug Project',
          'created_at': '2026-05-06T10:44:04Z',
          'model_data': {
            '_cost': {
              'estimates': {
                'basic': '15,00,000',
                'standard': '20,00,000',
                'premium': '25,00,000'
              },
              'room_breakdown': [
                {'name': 'Living Room', 'area': 250, 'cost': '4,50,000'},
                {'name': 'Kitchen', 'area': 120, 'cost': '3,00,000'},
              ]
            },
            '_vastu': {
              'score': 85,
              'grade': 'A',
              'strengths': ['Entrance in East', 'Kitchen in SE'],
              'violations': ['Toilet in NE'],
              'suggestions': ['Add a plant in NE'],
            }
          }
        },
      ),
    ),
  ));
}
