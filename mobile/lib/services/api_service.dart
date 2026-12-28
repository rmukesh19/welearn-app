import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/welearn_models.dart';

/// Connects to the Node.js + Express + Firebase backend API.
/// Uses 10.0.2.2 on Android emulators and localhost elsewhere.
class ApiService {
  final String baseUrl;
  ApiService({String? baseUrl})
      : baseUrl = baseUrl ??
            (!kIsWeb && defaultTargetPlatform == TargetPlatform.android
                ? 'http://10.0.2.2:4000/api/v1'
                : 'http://localhost:4000/api/v1');

  Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 2));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 3));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<void> syncProfilePatch(Map<String, dynamic> patch) async {
    try {
      await http
          .patch(
            Uri.parse('$baseUrl/profile'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(patch),
          )
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  Future<void> revokeSession(String sessionId) async {
    try {
      await http
          .delete(Uri.parse('$baseUrl/sessions/$sessionId'))
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  Future<void> signOutOtherSessions() async {
    try {
      await http
          .post(Uri.parse('$baseUrl/sessions/sign-out-others'))
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  Future<void> removeDownload(String courseId) async {
    try {
      await http
          .delete(Uri.parse('$baseUrl/downloads/$courseId'))
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  Future<void> upvoteQuestion(String id) async {
    await postJson('/questions/$id/upvote', {});
  }

  Future<void> createQuestion({
    required String title,
    required String body,
    required String courseId,
  }) async {
    await postJson('/questions', {
      'title': title,
      'body': body,
      'courseId': courseId,
    });
  }

  Future<void> addReply(String questionId, String body) async {
    await postJson('/questions/$questionId/replies', {'body': body});
  }

  /// Seed data matching the exact WeLearn screenshots so the UI works offline
  /// or before Firebase credentials are configured.
  static UserProfile initialUser() => const UserProfile(
        id: 'maya-lindqvist',
        name: 'Maya Lindqvist',
        firstName: 'Maya',
        initials: 'ML',
        email: 'maya@welearn.example',
        streakDays: 12,
        streakWeek: [true, true, true, true, true, false, false],
        weeklyMinutes: [18, 24, 12, 30, 22, 0, 0],
        totalWeeklyMinutes: 106,
        twoStepEnabled: true,
        biometricEnabled: true,
        wifiOnlyDownloads: true,
        dailyReminder: true,
        liveClasses: true,
        questionReplies: true,
      );

  static List<ActiveSession> initialSessions() => const [
        ActiveSession(
          id: 'sess-iphone',
          device: 'iPhone',
          location: 'Gothenburg, active now',
          icon: 'phone',
          isCurrent: true,
        ),
        ActiveSession(
          id: 'sess-macbook',
          device: 'MacBook Air, Chrome',
          location: 'Gothenburg, 3 hours ago',
          icon: 'laptop',
          isCurrent: false,
        ),
        ActiveSession(
          id: 'sess-ipad',
          device: 'iPad, WeLearn app',
          location: 'Malmö, 9 December',
          icon: 'tablet',
          isCurrent: false,
        ),
      ];

  static List<Course> initialCourses() => [
        Course(
          id: 'user-research-that-ships',
          title: 'User Research That Ships',
          subtitle: 'Turn raw interview notes into decisions your whole team trusts.',
          category: 'Design',
          level: 'Intermediate',
          durationLabel: '6 h',
          rating: 4.9,
          ratingCount: 312,
          instructor: const Instructor(
            name: 'Amara Okafor',
            initials: 'AO',
            role: 'Staff Product Researcher',
            bio: 'Has led research sprints for mobile products used by millions.',
          ),
          artStyle: 'research',
          featured: false,
          enrolled: true,
          completed: false,
          saved: true,
          offline: true,
          offlineSizeMb: 212,
          totalLessons: 11,
          completedLessons: 6,
          nextLessonTitle: 'Group notes into themes',
          nextLessonDuration: '2 min',
          lessons: const [
            CourseLesson(id: 'l1', title: 'Frame the research question', duration: '5 min', completed: true),
            CourseLesson(id: 'l2', title: 'Recruit the right five people', duration: '6 min', completed: true),
            CourseLesson(id: 'l3', title: 'Write prompts, not leading questions', duration: '7 min', completed: true),
            CourseLesson(id: 'l4', title: 'Run calm 30-minute interviews', duration: '8 min', completed: true),
            CourseLesson(id: 'l5', title: 'Capture one observation per note', duration: '6 min', completed: true),
            CourseLesson(id: 'l6', title: 'Group notes into themes', duration: '2 min', current: true),
            CourseLesson(id: 'l7', title: 'Name the insight', duration: '6 min'),
            CourseLesson(id: 'l8', title: 'Share findings that change roadmaps', duration: '7 min'),
          ],
        ),
        Course(
          id: 'python-from-zero',
          title: 'Python From Zero',
          subtitle: 'Write small programs that do useful things. No earlier experience needed.',
          category: 'Code',
          level: 'Beginner',
          durationLabel: '4 h 20 min',
          rating: 4.8,
          ratingCount: 241,
          instructor: const Instructor(
            name: 'Kenji Mori',
            initials: 'KM',
            role: 'Software engineer',
            bio: 'Kenji builds internal tools and writes patient explanations. Every lesson ends with code that runs.',
          ),
          artStyle: 'python',
          featured: true,
          enrolled: false,
          completed: false,
          saved: true,
          offline: false,
          offlineSizeMb: 180,
          totalLessons: 7,
          completedLessons: 0,
          nextLessonTitle: 'Get started',
          nextLessonDuration: '4 min',
          lessons: const [
            CourseLesson(id: 'p1', title: 'Get started', duration: '4 min', current: true),
            CourseLesson(id: 'p2', title: 'Variables and numbers', duration: '7 min'),
            CourseLesson(id: 'p3', title: 'Text and formatting', duration: '6 min'),
            CourseLesson(id: 'p4', title: 'Decisions with if/else', duration: '8 min'),
            CourseLesson(id: 'p5', title: 'Lists and loops', duration: '9 min'),
            CourseLesson(id: 'p6', title: 'Functions you reuse', duration: '8 min'),
            CourseLesson(id: 'p7', title: 'Mini project: habit tracker', duration: '6 min'),
          ],
        ),
        Course(
          id: 'ml-foundations',
          title: 'Machine Learning Foundations',
          subtitle: 'Build intuition for models, features, and evaluation without dense math.',
          category: 'Data',
          level: 'Advanced',
          durationLabel: '12 h',
          rating: 4.7,
          ratingCount: 184,
          instructor: const Instructor(
            name: 'Priya Krishnan',
            initials: 'PK',
            role: 'Applied ML Lead',
            bio: 'Turns real-world datasets into dependable recommendation systems.',
          ),
          artStyle: 'ml',
          featured: true,
          enrolled: false,
          completed: false,
          saved: false,
          offline: false,
          offlineSizeMb: 340,
          totalLessons: 14,
          completedLessons: 0,
          nextLessonTitle: 'What makes a model learn',
          nextLessonDuration: '5 min',
          lessons: const [
            CourseLesson(id: 'm1', title: 'What makes a model learn', duration: '5 min', current: true),
            CourseLesson(id: 'm2', title: 'Splitting train and test sets', duration: '8 min'),
            CourseLesson(id: 'm3', title: 'Evaluating precision and recall', duration: '10 min'),
          ],
        ),
        Course(
          id: 'sql-for-curious-people',
          title: 'SQL for Curious People',
          subtitle: 'Answer your own product questions with clean, readable queries.',
          category: 'Data',
          level: 'Beginner',
          durationLabel: '3 h',
          rating: 4.8,
          ratingCount: 162,
          instructor: const Instructor(
            name: 'David Chen',
            initials: 'DC',
            role: 'Analytics Engineer',
            bio: 'Teaches practical SQL focused on everyday reporting.',
          ),
          artStyle: 'sql',
          featured: false,
          enrolled: true,
          completed: false,
          saved: false,
          offline: false,
          offlineSizeMb: 120,
          totalLessons: 7,
          completedLessons: 3,
          nextLessonTitle: 'Practice together',
          nextLessonDuration: '5 min',
          lessons: const [
            CourseLesson(id: 's1', title: 'Selecting your first rows', duration: '5 min', completed: true),
            CourseLesson(id: 's2', title: 'Filtering with WHERE', duration: '6 min', completed: true),
            CourseLesson(id: 's3', title: 'Grouping and counting', duration: '7 min', completed: true),
            CourseLesson(id: 's4', title: 'Practice together', duration: '5 min', current: true),
          ],
        ),
        Course(
          id: 'speak-so-people-listen',
          title: 'Speak So People Listen',
          subtitle: 'Practical structure and calm pacing for presentations and reviews.',
          category: 'Business',
          level: 'Beginner',
          durationLabel: '2 h 40 min',
          rating: 4.9,
          ratingCount: 205,
          instructor: const Instructor(
            name: 'Leila Haddad',
            initials: 'LH',
            role: 'Executive Coach',
            bio: 'Helps engineers, designers, and founders deliver crisp updates.',
          ),
          artStyle: 'speak',
          featured: false,
          enrolled: true,
          completed: true,
          saved: false,
          offline: true,
          offlineSizeMb: 192,
          totalLessons: 7,
          completedLessons: 7,
          nextLessonTitle: 'Completed',
          nextLessonDuration: '0 min',
          lessons: const [
            CourseLesson(id: 'sp1', title: 'Open with the takeaway', duration: '4 min', completed: true),
            CourseLesson(id: 'sp2', title: 'Cut filler words', duration: '6 min', completed: true),
          ],
        ),
      ];

  static List<QuizQuestion> initialQuiz() => const [
        QuizQuestion(
          id: 'q1',
          prompt: 'What is the first step after your interviews are finished?',
          options: [
            QuizOption(id: 'A', text: 'Write the final report'),
            QuizOption(id: 'B', text: 'Put one observation on each note'),
            QuizOption(id: 'C', text: 'Name the themes'),
            QuizOption(id: 'D', text: 'Run more interviews'),
          ],
          correctId: 'B',
          explanation:
              'Single observations can be moved around freely. Themes come out of that movement.',
        ),
        QuizQuestion(
          id: 'q2',
          prompt: 'What makes a good theme name during synthesis?',
          options: [
            QuizOption(id: 'A', text: 'A single word like "Navigation"'),
            QuizOption(id: 'B', text: 'A claim someone could disagree with'),
            QuizOption(id: 'C', text: 'The interview participant number'),
            QuizOption(id: 'D', text: 'A copy of the product roadmap'),
          ],
          correctId: 'B',
          explanation:
              'Specific claims turn vague buckets into actionable insights your team can test.',
        ),
        QuizQuestion(
          id: 'q3',
          prompt: 'How many observations per 30-minute interview is typical?',
          options: [
            QuizOption(id: 'A', text: '2 to 4 notes'),
            QuizOption(id: 'B', text: '20 to 30 notes'),
            QuizOption(id: 'C', text: '100+ notes'),
            QuizOption(id: 'D', text: 'Only quotes that mention bugs'),
          ],
          correctId: 'B',
          explanation:
              'Aim for 20 to 30 notes per interview—leave filler in the transcript.',
        ),
        QuizQuestion(
          id: 'q4',
          prompt: 'When should you invite stakeholders to view findings?',
          options: [
            QuizOption(id: 'A', text: 'Before you have drafted themes'),
            QuizOption(id: 'B', text: 'Only in a 60-slide deck next quarter'),
            QuizOption(id: 'C', text: 'While insights are fresh, with evidence clips'),
            QuizOption(id: 'D', text: 'Never—keep research inside design'),
          ],
          correctId: 'C',
          explanation:
              'Short, fresh readouts grounded in real observations drive faster decisions.',
        ),
      ];

  static List<BadgeItem> initialBadges() => const [
        BadgeItem(id: 'streak-7', title: '7-day streak', color: 'sun', unlocked: true, icon: 'flame'),
        BadgeItem(id: 'first-cert', title: 'First certificate', color: 'lilac', unlocked: true, icon: 'cert'),
        BadgeItem(id: 'three-certs', title: 'Three certificates', subtitle: 'Locked', color: 'neutral', unlocked: false, icon: 'lock'),
      ];

  static CertificateData initialCertificate() => const CertificateData(
        id: 'speak-7k2m',
        recipientName: 'Maya Lindqvist',
        courseTitle: 'Speak So People Listen',
        instructorName: 'Leila Haddad',
        instructorRole: 'Instructor',
        issuedDate: '12 Dec 2026',
        publicUrl: 'welearn.example/c/speak-7k2m',
      );

  static List<CommunityQuestion> initialQuestions() => [
        CommunityQuestion(
          id: 'comm-1',
          authorName: 'Daniel Kim',
          authorInitials: 'DK',
          authorColor: 'lilac',
          timeAgo: '2h ago',
          title: 'How many notes per interview is normal?',
          body:
              'I ended up with 84 notes from one 30 minute interview. Grouping them took me longer than the interview did. Is that expected?',
          context: 'User Research That Ships · Group notes into themes',
          upvotes: 18,
          solved: true,
          courseId: 'user-research-that-ships',
          replies: [
            CommunityReply(
              id: 'rep-1',
              authorName: 'Amara Okafor',
              authorInitials: 'AO',
              authorColor: 'coral',
              isMentor: true,
              timeAgo: '1h ago',
              body:
                  'It is common the first few times. Aim for 20 to 30 per interview. If a note would not change your decision, leave it in the transcript.',
              upvotes: 24,
            ),
            CommunityReply(
              id: 'rep-2',
              authorName: 'Sofia Marin',
              authorInitials: 'SM',
              authorColor: 'mint',
              isMentor: false,
              timeAgo: '42m ago',
              body: 'Tagging only moments of friction or surprise cut my note count in half.',
              upvotes: 6,
            ),
          ],
        ),
        CommunityQuestion(
          id: 'comm-2',
          authorName: 'Noor Aziz',
          authorInitials: 'NA',
          authorColor: 'mint',
          timeAgo: '5h ago',
          title: 'LEFT JOIN gives me more rows than I started with',
          body:
              'Joining orders to line items multiplies each order. Should I aggregate line items first in a CTE?',
          context: 'SQL for Curious People · Practice together',
          upvotes: 11,
          solved: false,
          courseId: 'sql-for-curious-people',
          replies: [
            CommunityReply(
              id: 'rep-3',
              authorName: 'David Chen',
              authorInitials: 'DC',
              authorColor: 'sun',
              isMentor: true,
              timeAgo: '3h ago',
              body:
                  'Yes! Aggregating the right-hand table to one row per order_id keeps the join 1-to-1.',
              upvotes: 9,
            ),
          ],
        ),
        CommunityQuestion(
          id: 'comm-3',
          authorName: 'Ben Whitlock',
          authorInitials: 'BW',
          authorColor: 'sun',
          timeAgo: '1d ago',
          title: 'Any drills for speaking slower when nervous?',
          body:
              'My pacing speeds up right after the opening slide. What worked for you before a live review?',
          context: 'Speak So People Listen · Cut filler words',
          upvotes: 7,
          solved: false,
          courseId: 'speak-so-people-listen',
          replies: [],
        ),
      ];
}
