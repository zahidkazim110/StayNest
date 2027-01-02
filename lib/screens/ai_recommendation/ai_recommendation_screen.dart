import 'package:flutter/material.dart';

import '../../components/app_icon.dart';
import '../../components/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../models/hostel.dart';
import '../agent/hostel_agent_screen.dart';
import '../../core/theme/app_text.dart';

/// A short form for students who would rather tap than type. The answers are
/// turned into one sentence and handed to the hostel agent, which then
/// searches and explains its picks step by step.
class AIRecommendationScreen extends StatefulWidget {
  final List<Hostel> hostels;

  const AIRecommendationScreen({super.key, required this.hostels});

  @override
  State<AIRecommendationScreen> createState() => _AIRecommendationScreenState();
}

class _AIRecommendationScreenState extends State<AIRecommendationScreen> {
  String selectedCity = 'Islamabad';
  String selectedRoom = 'Any';
  double maxBudget = 20000;

  final Set<String> selectedFacilities = {};

  final List<String> facilities = ['Wi-Fi', 'Laundry', 'Mess', 'AC'];

  /// The sentence the agent receives, written the way a student would say it.
  String get prompt {
    final room = selectedRoom == 'Any' ? 'Hostel' : '$selectedRoom room';
    final wanted = facilities.where(selectedFacilities.contains).toList();
    final extras = wanted.isEmpty ? '' : ' with ${wanted.join(' and ')}';
    return '$room$extras under ${maxBudget.round()} in $selectedCity';
  }

  void askAgent() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HostelAgentScreen(
          hostels: widget.hostels,
          initialPrompt: prompt,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Guided search')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Reveal(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon(
                    AppIcons.autoAwesomeRounded,
                    color: Colors.white,
                    size: AppIconSize.lg,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Find your ideal hostel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: AppText.headline,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Choose what matters. The agent searches the listings, checks free beds and explains every pick.',
                    style: TextStyle(color: Colors.white, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('Choose your city'),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            icon: const AppIcon(AppIcons.dropdown),
            initialValue: selectedCity,
            decoration: _inputDecoration('Select city'),
            items: const [
              DropdownMenuItem(value: 'Islamabad', child: Text('Islamabad')),
              DropdownMenuItem(value: 'Rawalpindi', child: Text('Rawalpindi')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedCity = value);
              }
            },
          ),
          const SizedBox(height: 22),
          _sectionTitle('Maximum monthly budget'),
          Text(
            'PKR ${maxBudget.round()}',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: AppText.subtitle,
            ),
          ),
          Slider(
            value: maxBudget,
            min: 5000,
            max: 40000,
            divisions: 35,
            activeColor: AppColors.primary,
            label: 'PKR ${maxBudget.round()}',
            onChanged: (value) {
              setState(() => maxBudget = value);
            },
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text('PKR 5,000'), Text('PKR 40,000')],
          ),
          const SizedBox(height: 22),
          _sectionTitle('Preferred room type'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: ['Any', 'Single', 'Double', 'Shared'].map((room) {
              return ChoiceChip(
                label: Text(room),
                selected: selectedRoom == room,
                selectedColor: AppColors.primaryLight,
                onSelected: (_) {
                  setState(() => selectedRoom = room);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          _sectionTitle('Required facilities'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 5,
            children: facilities.map((facility) {
              return FilterChip(
                label: Text(facility),
                selected: selectedFacilities.contains(facility),
                selectedColor: AppColors.primaryLight,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      selectedFacilities.add(facility);
                    } else {
                      selectedFacilities.remove(facility);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'The agent will be asked',
                  style: TextStyle(
                    fontSize: AppText.small,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  prompt,
                  style: const TextStyle(
                    fontSize: AppText.body,
                    height: 1.4,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: askAgent,
              icon: const AppIcon(AppIcons.autoAwesome, color: Colors.white),
              label: const Text('Ask the agent'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: AppText.subtitle,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}
