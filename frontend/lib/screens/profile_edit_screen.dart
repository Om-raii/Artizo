import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';

class ProfileEditScreen extends StatefulWidget {
  final UserModel? user;
  const ProfileEditScreen({Key? key, this.user}) : super(key: key);

  @override
  ProfileEditScreenState createState() => ProfileEditScreenState();
}

class ProfileEditScreenState extends State<ProfileEditScreen> {
  late TextEditingController _experienceController;
  late TextEditingController _degreeController;

  @override
  void initState() {
    super.initState();
    final user = widget.user ??
        UserModel(
          id: '',
          name: 'Demo User',
          email: 'demo@example.com',
          role: 'user',
          availableRoles: ['user'],
        );
    _experienceController = TextEditingController(text: user.experience ?? '');
    _degreeController = TextEditingController(text: user.degreeProgram ?? '');
  }

  @override
  void dispose() {
    _experienceController.dispose();
    _degreeController.dispose();
    super.dispose();
  }

  // Minimal UI placeholder
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.secondaryColor,
      appBar: AppBar(
        title: Text('Edit Profile', style: GoogleFonts.poppins()),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const Center(child: Text('Profile Edit Placeholder')),
    );
  }
}
