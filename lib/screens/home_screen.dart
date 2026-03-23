import 'package:flutter/material.dart';
import 'package:appcombt/screens/ztl_screen.dart';
import 'package:appcombt/screens/disabili_screen.dart';
// import 'disabili_screen.dart';
// import 'altro_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<Map<String, dynamic>> menuItems = [
    {
      "title": "ZTL",
      "icon": Icons.directions_car,
      "screen": ZtlScreen(),
    },
    {
      "title": "Disabili",
      "icon": Icons.accessible,
      "screen": DisabiliScreen(), 
    },
    {
      "title": "Altro",
      "icon": Icons.more_horiz,
      "screen": Placeholder(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: menuItems.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final item = menuItems[index];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => item["screen"]),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item["icon"], size: 50),
                    SizedBox(height: 10),
                    Text(
                      item["title"],
                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}