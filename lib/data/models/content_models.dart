import 'package:cloud_firestore/cloud_firestore.dart';

class Tip {
  final String id;
  final String title;
  final String thumbnail;
  final String videoUrl;
  final String content;   // blog body (used mainly by inhacks)
  final String section;   // 'tips' | 'inhacks'
  Tip({
    required this.id,
    required this.title,
    this.thumbnail = '',
    this.videoUrl = '',
    this.content = '',
    this.section = 'tips',
  });
  factory Tip.fromMap(String id, Map<String, dynamic> m) => Tip(
        id: id,
        title: m['title'] ?? '',
        thumbnail: m['thumbnail'] ?? '',
        videoUrl: m['videoUrl'] ?? '',
        content: m['content'] ?? '',
        section: m['section'] ?? 'tips',
      );
}

class AudioTrack {
  final String id;
  final String title;
  final String cover;
  final String audioUrl;  // direct Instagram audio link
  AudioTrack({required this.id, required this.title, this.cover = '', this.audioUrl = ''});
  factory AudioTrack.fromMap(String id, Map<String, dynamic> m) => AudioTrack(
        id: id,
        title: m['title'] ?? '',
        cover: m['cover'] ?? '',
        audioUrl: m['audioUrl'] ?? '',
      );
}

class Review {
  final String id;
  final String reviewer;
  final double rating;
  final String text;
  final DateTime date;
  Review({required this.id, required this.reviewer, required this.rating, required this.text, required this.date});
  factory Review.fromMap(String id, Map<String, dynamic> m) => Review(
        id: id,
        reviewer: m['reviewer'] ?? '',
        rating: (m['rating'] ?? 0).toDouble(),
        text: m['text'] ?? '',
        date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

class Referral {
  final String id;
  final String name;
  final int earned;
  final String status; // successful | pending
  final DateTime date;
  Referral({required this.id, required this.name, required this.earned, required this.status, required this.date});
  factory Referral.fromMap(String id, Map<String, dynamic> m) => Referral(
        id: id,
        name: m['name'] ?? '',
        earned: (m['earned'] ?? 0) as int,
        status: m['status'] ?? 'pending',
        date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}