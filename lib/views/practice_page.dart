import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ticked/constants/colors.dart';
import 'package:ticked/constants/firestore_paths.dart';

class PracticePage extends StatefulWidget {
  const new({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  List<Map<String, dynamic>> users = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () async {
            final FirebaseFirestore firestore = FirebaseFirestore.instance;
            final allUsers = await firestore
                .collection(AppFirestorePaths.users)
                .get();
            users = allUsers.docs
                .map(
                  (e) => e.data(),
                )
                .toList();
            setState(() {});
          },
          icon: Icon(
            Icons.refresh,
            color: AppColors.primaryPurple,
            size: 50,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.paleLavender,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        users[index]["name"],
                        style: GoogleFonts.googleSansFlex(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(users[index]["email"]),
                    ],
                  ),
                );
              },
              itemCount: users.length,
            ),
          ),
        ],
      ),
    );
  }
}
