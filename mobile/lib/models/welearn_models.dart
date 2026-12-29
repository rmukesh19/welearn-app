class UserProfile {
  final String id;
  final String name;
  final String firstName;
  final String initials;
  final String email;
  final int streakDays;
  final List<bool> streakWeek;
  final List<int> weeklyMinutes;
  final int totalWeeklyMinutes;
  final bool twoStepEnabled;
  final bool biometricEnabled;
  final bool wifiOnlyDownloads;
  final bool dailyReminder;
  final bool liveClasses;
  final bool questionReplies;

  const UserProfile({
    required this.id,
    required this.name,
    required this.firstName,
    required this.initials,
    required this.email,
    required this.streakDays,
    required this.streakWeek,
    required this.weeklyMinutes,
    required this.totalWeeklyMinutes,
    required this.twoStepEnabled,
    required this.biometricEnabled,
    required this.wifiOnlyDownloads,
    required this.dailyReminder,
    required this.liveClasses,
    required this.questionReplies,
  });

  UserProfile copyWith({
    String? name,
    String? firstName,
    String? initials,
    String? email,
    bool? twoStepEnabled,
    bool? biometricEnabled,
    bool? wifiOnlyDownloads,
    bool? dailyReminder,
    bool? liveClasses,
    bool? questionReplies,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      firstName: firstName ?? this.firstName,
      initials: initials ?? this.initials,
      email: email ?? this.email,
      streakDays: streakDays,
      streakWeek: streakWeek,
      weeklyMinutes: weeklyMinutes,
      totalWeeklyMinutes: totalWeeklyMinutes,
      twoStepEnabled: twoStepEnabled ?? this.twoStepEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      wifiOnlyDownloads: wifiOnlyDownloads ?? this.wifiOnlyDownloads,
      dailyReminder: dailyReminder ?? this.dailyReminder,
      liveClasses: liveClasses ?? this.liveClasses,
      questionReplies: questionReplies ?? this.questionReplies,
    );
  }
}

class ActiveSession {
  final String id;
  final String device;
  final String location;
  final String icon;
  final bool isCurrent;

  const ActiveSession({
    required this.id,
    required this.device,
    required this.location,
    required this.icon,
    required this.isCurrent,
  });
}

class CourseMaterial {
  final String id;
  final String title;
  final String type; // video | pdf | note | link
  final String url;
  final String duration;

  const CourseMaterial({
    required this.id,
    required this.title,
    required this.type,
    required this.url,
    required this.duration,
  });
}

class CourseLesson {
  final String id;
  final String title;
  final String duration;
  final bool completed;
  final bool current;

  const CourseLesson({
    required this.id,
    required this.title,
    required this.duration,
    this.completed = false,
    this.current = false,
  });
}

class Instructor {
  final String name;
  final String initials;
  final String role;
  final String bio;

  const Instructor({
    required this.name,
    required this.initials,
    required this.role,
    required this.bio,
  });
}

class Course {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String level;
  final String durationLabel;
  final double rating;
  final int ratingCount;
  final Instructor instructor;
  final String artStyle;
  final bool featured;
  bool enrolled;
  bool completed;
  bool saved;
  bool offline;
  final int offlineSizeMb;
  final int totalLessons;
  int completedLessons;
  final String nextLessonTitle;
  final String nextLessonDuration;
  final List<CourseLesson> lessons;
  final List<CourseMaterial> materials;

  Course({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.level,
    required this.durationLabel,
    required this.rating,
    required this.ratingCount,
    required this.instructor,
    required this.artStyle,
    required this.featured,
    required this.enrolled,
    required this.completed,
    required this.saved,
    required this.offline,
    required this.offlineSizeMb,
    required this.totalLessons,
    required this.completedLessons,
    required this.nextLessonTitle,
    required this.nextLessonDuration,
    required this.lessons,
    this.materials = const [],
  });

  double get progress =>
      totalLessons == 0 ? 0 : (completedLessons / totalLessons).clamp(0.0, 1.0);
  int get progressPercent => (progress * 100).round();
}

class QuizOption {
  final String id;
  final String text;
  const QuizOption({required this.id, required this.text});
}

class QuizQuestion {
  final String id;
  final String prompt;
  final List<QuizOption> options;
  final String correctId;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctId,
    required this.explanation,
  });
}

class BadgeItem {
  final String id;
  final String title;
  final String? subtitle;
  final String color;
  final bool unlocked;
  final String icon;

  const BadgeItem({
    required this.id,
    required this.title,
    this.subtitle,
    required this.color,
    required this.unlocked,
    required this.icon,
  });
}

class CertificateData {
  final String id;
  final String recipientName;
  final String courseTitle;
  final String instructorName;
  final String instructorRole;
  final String issuedDate;
  final String publicUrl;

  const CertificateData({
    required this.id,
    required this.recipientName,
    required this.courseTitle,
    required this.instructorName,
    required this.instructorRole,
    required this.issuedDate,
    required this.publicUrl,
  });
}

class CommunityReply {
  final String id;
  final String authorName;
  final String authorInitials;
  final String authorColor;
  final bool isMentor;
  final String timeAgo;
  final String body;
  int upvotes;
  bool upvoted;

  CommunityReply({
    required this.id,
    required this.authorName,
    required this.authorInitials,
    required this.authorColor,
    required this.isMentor,
    required this.timeAgo,
    required this.body,
    required this.upvotes,
    this.upvoted = false,
  });
}

class CommunityQuestion {
  final String id;
  final String authorName;
  final String authorInitials;
  final String authorColor;
  final String timeAgo;
  final String title;
  final String body;
  final String context;
  int upvotes;
  bool upvoted;
  final bool solved;
  final String courseId;
  final List<CommunityReply> replies;

  CommunityQuestion({
    required this.id,
    required this.authorName,
    required this.authorInitials,
    required this.authorColor,
    required this.timeAgo,
    required this.title,
    required this.body,
    required this.context,
    required this.upvotes,
    this.upvoted = false,
    required this.solved,
    required this.courseId,
    required this.replies,
  });
}
