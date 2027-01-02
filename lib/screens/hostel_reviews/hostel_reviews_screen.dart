import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../models/hostel.dart';
import '../../models/hostel_catalog.dart';
import '../../models/profile_storage.dart';
import '../../core/theme/app_icons.dart';
import '../../components/app_icon.dart';
import '../../core/theme/app_text.dart';
import '../../core/events/app_event.dart';
import '../../core/events/app_events.dart';

class HostelReviewsScreen extends StatefulWidget {
  final Hostel hostel;
  const HostelReviewsScreen({super.key, required this.hostel});

  @override
  State<HostelReviewsScreen> createState() => _HostelReviewsScreenState();
}

class _HostelReviewsScreenState extends State<HostelReviewsScreen> {
  final commentController = TextEditingController();
  int selectedRating = 5;
  List<_LocalReview> reviews = [];

  /// Reviews that ship with a sample hostel. Never written back to storage.
  List<_LocalReview> seeded = [];
  bool loading = true;

  String get _storageKey {
    final slug = widget.hostel.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return 'staynest_reviews_$slug';
  }

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    final loaded = raw.map(_LocalReview.decode).toList();
    final sample = await HostelCatalog.sampleReviewsFor(widget.hostel.id);
    final bundled = sample
        .map((item) => _LocalReview(
              rating: item.rating,
              comment: item.comment,
              author: item.author,
            ))
        .toList();
    if (!mounted) return;
    setState(() {
      reviews = loaded;
      seeded = bundled;
      loading = false;
    });
  }

  Future<void> _submitReview() async {
    final comment = commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please write a short review first.')));
      return;
    }
    final profile = await ProfileStorage.getProfile();
    final name = profile?.fullName.trim() ?? '';
    final review = _LocalReview(
      rating: selectedRating,
      comment: comment,
      author: name.isEmpty ? _LocalReview.defaultAuthor : name,
    );
    final updated = [review, ...reviews];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, updated.map((item) => item.encode()).toList());
    AppEvents.fire(AppEventName.reviewSubmitted, {
      'hostel': widget.hostel.name,
      'rating': selectedRating,
    });
    if (!mounted) return;
    setState(() {
      reviews = updated;
      commentController.clear();
      selectedRating = 5;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thanks! Your review was saved on this phone.')));
  }

  @override
  Widget build(BuildContext context) {
    final shown = [...reviews, ...seeded];
    final average = shown.isEmpty ? null : shown.map((e) => e.rating).reduce((a, b) => a + b) / shown.length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Reviews & Ratings', style: TextStyle(fontWeight: FontWeight.bold))),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.hostel.name, style: const TextStyle(fontSize: AppText.subtitle, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 8),
                    Row(children: [
                      const AppIcon(AppIcons.starRounded, color: AppColors.gold),
                      const SizedBox(width: 5),
                      Text(average == null ? 'No reviews yet' : '${average.toStringAsFixed(1)} / 5', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const Spacer(),
                      Text('${shown.length} review(s)', style: const TextStyle(fontSize: AppText.small, color: AppColors.textSecondary)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 20),
                const Text('Write a review', style: TextStyle(fontSize: AppText.subtitle, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Your rating', style: TextStyle(fontSize: AppText.small, color: AppColors.textSecondary)),
                    const SizedBox(height: 5),
                    Row(children: List.generate(5, (index) => IconButton(
                      tooltip: 'Rate ${index + 1} out of 5',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => selectedRating = index + 1),
                      icon: AppIcon(index < selectedRating ? AppIcons.starRounded : AppIcons.starOutlineRounded, color: AppColors.gold, size: AppIconSize.lg),
                    ))),
                    TextField(
                      controller: commentController,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 400,
                      decoration: InputDecoration(hintText: 'Share your experience...', filled: true, fillColor: AppColors.background, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border))),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _submitReview, icon: const AppIcon(AppIcons.rateReviewOutlined), label: const Text('Submit review'))),
                  ]),
                ),
                const SizedBox(height: 20),
                const Text('Student reviews', style: TextStyle(fontSize: AppText.subtitle, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                if (shown.isEmpty)
                  const Padding(padding: EdgeInsets.all(18), child: Text('No reviews yet. Be the first to share your experience.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)))
                else
                  ...shown.map((review) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const CircleAvatar(radius: 15, backgroundColor: AppColors.primaryLight, child: AppIcon(AppIcons.person, size: AppIconSize.xs, color: AppColors.primary)),
                        const SizedBox(width: 9),
                        Expanded(child: Text(review.author, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                        ...List.generate(review.rating, (_) => const AppIcon(AppIcons.starRounded, size: AppIconSize.xs, color: AppColors.gold)),
                      ]),
                      const SizedBox(height: 10),
                      Text(review.comment, style: const TextStyle(fontSize: AppText.small, height: 1.4, color: AppColors.textSecondary)),
                    ]),
                  )),
                const SizedBox(height: 8),
                const Text('Reviews you write are saved on this phone and are not shared with other users yet.', textAlign: TextAlign.center, style: TextStyle(fontSize: AppText.small, color: AppColors.textMuted)),
              ],
            ),
    );
  }
}

class _LocalReview {
  static const String defaultAuthor = 'StayNest student';

  final int rating;
  final String comment;
  final String author;

  const _LocalReview({
    required this.rating,
    required this.comment,
    this.author = defaultAuthor,
  });

  String encode() => jsonEncode({
        'rating': rating,
        'comment': comment,
        'author': author,
      });

  /// Reads the current JSON format and the older "rating|comment" format.
  static _LocalReview decode(String entry) {
    if (entry.startsWith('{')) {
      try {
        final map = jsonDecode(entry) as Map<String, dynamic>;
        return _LocalReview(
          rating: (map['rating'] as num?)?.toInt() ?? 5,
          comment: (map['comment'] as String?) ?? '',
          author: (map['author'] as String?) ?? defaultAuthor,
        );
      } catch (_) {
        // Fall through to the legacy format below.
      }
    }

    final parts = entry.split('|');
    return _LocalReview(
      rating: int.tryParse(parts.first) ?? 5,
      comment: parts.length > 1 ? parts.sublist(1).join('|') : '',
    );
  }
}
