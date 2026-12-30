import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/welearn_models.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  bool _darkMode = false;
  bool get darkMode => _darkMode;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  bool _authenticated = false;
  bool get authenticated => _authenticated;

  bool _backendConnected = false;
  bool get backendConnected => _backendConnected;

  int _selectedTab = 0;
  int get selectedTab => _selectedTab;

  UserProfile user = ApiService.initialUser();
  List<ActiveSession> sessions = ApiService.initialSessions();
  List<Course> courses = ApiService.initialCourses();
  List<QuizQuestion> quiz = ApiService.initialQuiz();
  List<BadgeItem> badges = ApiService.initialBadges();
  CertificateData certificate = ApiService.initialCertificate();
  List<CommunityQuestion> questions = ApiService.initialQuestions();

  bool _loading = false;
  bool get loading => _loading;

  bool _hydrated = false;
  bool get hydrated => _hydrated;

  bool _onboardingDone = false;
  bool get onboardingDone => _onboardingDone;

  AppState() {
    _hydrateAndRefresh();
  }

  /// Restores saved session, user identity, dark mode, and preferences (AsyncStorage).
  Future<void> _hydrateAndRefresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _onboardingDone = prefs.getBool('onboarding_done') ?? false;
      _authenticated = prefs.getBool('is_authenticated') ?? false;

      final savedName = prefs.getString('user_name');
      final savedFirst = prefs.getString('user_first_name');
      final savedInitials = prefs.getString('user_initials');
      final savedEmail = prefs.getString('user_email');
      final saved2fa = prefs.getBool('two_step_enabled');
      final savedBio = prefs.getBool('biometric_enabled');
      final savedWifi = prefs.getBool('wifi_only_downloads');

      user = user.copyWith(
        name: savedName,
        firstName: savedFirst,
        initials: savedInitials,
        email: savedEmail,
        twoStepEnabled: saved2fa,
        biometricEnabled: savedBio,
        wifiOnlyDownloads: savedWifi,
      );
    } catch (e) {
      debugPrint('SharedPreferences hydrate skipped: $e');
    } finally {
      _hydrated = true;
      notifyListeners();
    }
    await refreshAll();
  }

  Future<void> _saveAuthPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_authenticated', _authenticated);
      await prefs.setBool('onboarding_done', _onboardingDone);
      await prefs.setString('user_name', user.name);
      await prefs.setString('user_first_name', user.firstName);
      await prefs.setString('user_initials', user.initials);
      await prefs.setString('user_email', user.email);
    } catch (_) {}
  }

  Future<void> _saveBoolPref(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  void markOnboardingDone() {
    _onboardingDone = true;
    _saveBoolPref('onboarding_done', true);
    notifyListeners();
  }

  /// Fetches live data from the Node.js + Firebase backend (with offline fallback).
  Future<void> refreshAll() async {
    _loading = true;
    notifyListeners();
    try {
      final healthy = await api.checkHealth();
      _backendConnected = healthy;
      if (healthy) {
        final results = await Future.wait([
          api.fetchProfile(),
          api.fetchCourses(),
          api.fetchQuestions(),
          api.fetchSessions(),
          api.fetchQuiz(),
          api.fetchProgress(),
        ]);
        final p = results[0] as UserProfile?;
        final c = results[1] as List<Course>?;
        final q = results[2] as List<CommunityQuestion>?;
        final s = results[3] as List<ActiveSession>?;
        final qz = results[4] as List<QuizQuestion>?;
        final prog = results[5] as Map<String, dynamic>?;
        // Never overwrite the logged-in student's real identity with /profile!
        if (p != null && !_authenticated) {
          user = p;
        } else if (p != null && _authenticated) {
          user = p.copyWith(
            name: user.name,
            firstName: user.firstName,
            initials: user.initials,
            email: user.email,
          );
        }
        if (c != null && c.isNotEmpty) courses = c;
        if (q != null) questions = q;
        if (s != null) sessions = s;
        if (qz != null && qz.isNotEmpty) quiz = qz;
        if (prog != null) {
          final rawBadges = prog['badges'] as List?;
          if (rawBadges != null && rawBadges.isNotEmpty) {
            badges = rawBadges.map((br) {
              final b = br as Map<String, dynamic>;
              return BadgeItem(
                id: (b['id'] ?? '').toString(),
                title: (b['title'] ?? '').toString(),
                subtitle: b['subtitle']?.toString(),
                color: (b['color'] ?? 'neutral').toString(),
                unlocked: b['unlocked'] == true,
                icon: (b['icon'] ?? 'flame').toString(),
              );
            }).toList();
          }
          final rawCert = prog['certificate'] as Map<String, dynamic>?;
          if (rawCert != null) {
            certificate = CertificateData(
              id: (rawCert['id'] ?? '').toString(),
              recipientName: _authenticated
                  ? user.name
                  : (rawCert['recipientName'] ?? user.name).toString(),
              courseTitle: (rawCert['courseTitle'] ?? '').toString(),
              instructorName: (rawCert['instructorName'] ?? '').toString(),
              instructorRole: (rawCert['instructorRole'] ?? 'Instructor').toString(),
              issuedDate: (rawCert['issuedDate'] ?? '').toString(),
              publicUrl: (rawCert['publicUrl'] ?? '').toString(),
            );
          }
        }
      }
    } catch (_) {
      _backendConnected = false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void completeLesson(String courseId, {String? lessonId}) {
    final idx = courses.indexWhere((c) => c.id == courseId);
    if (idx != -1 && courses[idx].completedLessons < courses[idx].totalLessons) {
      courses[idx].completedLessons += 1;
      if (courses[idx].completedLessons >= courses[idx].totalLessons) {
        courses[idx].completed = true;
      }
      api.completeLesson(courseId, lessonId: lessonId);
      notifyListeners();
    }
  }

  void submitQuizScore(int score, int total) {
    api.submitQuiz(score, total);
  }

  void setTab(int index) {
    _selectedTab = index;
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _darkMode = value;
    _saveBoolPref('dark_mode', value);
    api.syncProfilePatch({'darkMode': value});
    notifyListeners();
  }

  void signIn({String? email, String? name}) {
    if ((email != null && email.isNotEmpty) || (name != null && name.isNotEmpty)) {
      final resolvedName = (name != null && name.trim().isNotEmpty)
          ? name.trim()
          : user.name;
      final parts = resolvedName.split(RegExp(r'\s+'));
      final first = parts.first;
      final initials = parts.length >= 2
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
      user = user.copyWith(
        email: (email != null && email.isNotEmpty) ? email : user.email,
        name: resolvedName,
        firstName: first,
        initials: initials,
      );
    }
    _authenticated = true;
    _onboardingDone = true;
    _selectedTab = 0;
    _saveAuthPrefs();
    notifyListeners();
    refreshAll();
  }

  /// Signs in with Google via Firebase Auth and forwards the ID token to Node.js.
  Future<String?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return 'cancelled';
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      final fbUser = userCred.user;
      final idToken = await fbUser?.getIdToken();

      await api.postJson('/auth/google', {
        'idToken': idToken,
        'email': fbUser?.email ?? googleUser.email,
        'name': fbUser?.displayName ?? googleUser.displayName,
      });

      signIn(
        email: fbUser?.email ?? googleUser.email,
        name: fbUser?.displayName ?? googleUser.displayName,
      );
      return null;
    } catch (e) {
      debugPrint('Google Sign-In error: $e');
      return e.toString();
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    _authenticated = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_authenticated', false);
    } catch (_) {}
    notifyListeners();
  }

  void toggleTwoStep(bool value) {
    user = user.copyWith(twoStepEnabled: value);
    _saveBoolPref('two_step_enabled', value);
    api.syncProfilePatch({'twoStepEnabled': value});
    notifyListeners();
  }

  void toggleBiometric(bool value) {
    user = user.copyWith(biometricEnabled: value);
    _saveBoolPref('biometric_enabled', value);
    api.syncProfilePatch({'biometricEnabled': value});
    notifyListeners();
  }

  void toggleWifiOnly(bool value) {
    user = user.copyWith(wifiOnlyDownloads: value);
    _saveBoolPref('wifi_only_downloads', value);
    api.syncProfilePatch({'wifiOnlyDownloads': value});
    notifyListeners();
  }

  void toggleNotification({
    bool? dailyReminder,
    bool? liveClasses,
    bool? questionReplies,
  }) {
    user = user.copyWith(
      dailyReminder: dailyReminder,
      liveClasses: liveClasses,
      questionReplies: questionReplies,
    );
    api.syncProfilePatch({
      'notifications': {
        'dailyReminder': user.dailyReminder,
        'liveClasses': user.liveClasses,
        'questionReplies': user.questionReplies,
      },
    });
    notifyListeners();
  }

  void revokeSession(String id) {
    sessions = sessions.where((s) => s.id != id || s.isCurrent).toList();
    api.revokeSession(id);
    notifyListeners();
  }

  void signOutOtherSessions() {
    sessions = sessions.where((s) => s.isCurrent).toList();
    api.signOutOtherSessions();
    notifyListeners();
  }

  void toggleCourseSaved(String courseId) {
    final idx = courses.indexWhere((c) => c.id == courseId);
    if (idx != -1) {
      courses[idx].saved = !courses[idx].saved;
      api.postJson('/courses/$courseId/save', {});
      notifyListeners();
    }
  }

  void enrollCourse(String courseId) {
    final idx = courses.indexWhere((c) => c.id == courseId);
    if (idx != -1) {
      courses[idx].enrolled = true;
      api.postJson('/courses/$courseId/enroll', {});
      notifyListeners();
    }
  }

  void removeOfflineDownload(String courseId) {
    final idx = courses.indexWhere((c) => c.id == courseId);
    if (idx != -1) {
      courses[idx].offline = false;
      api.removeDownload(courseId);
      notifyListeners();
    }
  }

  int get totalOfflineMb => courses
      .where((c) => c.offline)
      .fold(0, (sum, c) => sum + c.offlineSizeMb);

  Course get continueLearningCourse =>
      courses.firstWhere((c) => c.enrolled && !c.completed, orElse: () => courses.first);

  void toggleQuestionUpvote(String id) {
    final q = questions.firstWhere((item) => item.id == id);
    q.upvoted = !q.upvoted;
    q.upvotes += q.upvoted ? 1 : -1;
    api.upvoteQuestion(id);
    notifyListeners();
  }

  void addCommunityQuestion({required String title, required String body}) {
    final q = CommunityQuestion(
      id: 'comm-${DateTime.now().millisecondsSinceEpoch}',
      authorName: user.name,
      authorInitials: user.initials,
      authorColor: 'coral',
      timeAgo: 'Just now',
      title: title,
      body: body,
      context: 'User Research That Ships · Group notes into themes',
      upvotes: 1,
      upvoted: true,
      solved: false,
      courseId: 'user-research-that-ships',
      replies: [],
    );
    questions.insert(0, q);
    api.createQuestion(
      title: title,
      body: body,
      courseId: 'user-research-that-ships',
    );
    notifyListeners();
  }

  void addCommunityReply(String questionId, String body) {
    final q = questions.firstWhere((item) => item.id == questionId);
    q.replies.add(
      CommunityReply(
        id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
        authorName: user.name,
        authorInitials: user.initials,
        authorColor: 'cobalt',
        isMentor: false,
        timeAgo: 'Just now',
        body: body,
        upvotes: 0,
      ),
    );
    api.addReply(questionId, body);
    notifyListeners();
  }
}
