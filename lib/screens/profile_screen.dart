import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState
    extends State<ProfileScreen> {

  String userId = "";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {

    final prefs =
        await SharedPreferences.getInstance();

    setState(() {
      userId =
          prefs.getString("userId") ??
          "";
    });
  }

  Future<void> logout() async {

    final prefs =
        await SharedPreferences.getInstance();

    await prefs.clear();

    if (mounted) {

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (_) =>
              const LoginScreen(),
        ),

        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Profile"),
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(20),

        child: Column(
          children: [

            const CircleAvatar(
              radius: 45,
              child: Icon(
                Icons.person,
                size: 50,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            Card(
              child: ListTile(
                leading:
                    const Icon(
                  Icons.badge,
                ),

                title: const Text(
                  "User ID",
                ),

                subtitle:
                    Text(userId),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            SizedBox(
              width:
                  double.infinity,

              child:
                  ElevatedButton.icon(

                icon:
                    const Icon(
                  Icons.logout,
                ),

                label:
                    const Text(
                  "Logout",
                ),

                onPressed:
                    logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}