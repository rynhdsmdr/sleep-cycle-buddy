// lib/views/profile/personal_info_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/app_state_provider.dart';

class PersonalInfoPage extends StatelessWidget {
  const PersonalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppStateProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Info', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Stack(
                children: [
                  CircleAvatar(radius: 46, backgroundColor: Colors.amber, child: Icon(Icons.person, size: 46, color: Colors.black)),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(radius: 14, backgroundColor: AppColors.accentGold, child: Icon(Icons.edit, size: 14, color: Colors.black)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildStaticField('Full Name', appState.userName),
            const SizedBox(height: 20),
            _buildStaticField('Email Address', appState.userEmail),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12)),
          child: Text(value, style: const TextStyle(color: AppColors.textPrimary)),
        )
      ],
    );
  }
}