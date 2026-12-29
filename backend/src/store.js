import { db, isFirebaseConnected } from './firebase.js';
import {
  seedUser,
  seedSessions,
  seedCourses,
  seedQuizQuestions,
  seedBadges,
  seedCertificate,
  seedQuestions,
} from './seedData.js';

// In-memory state (used when Firebase credentials are not configured)
const mem = {
  user: structuredClone(seedUser),
  sessions: structuredClone(seedSessions),
  courses: structuredClone(seedCourses).map((c) => ({
    ...c,
    materials: c.materials || [
      {
        id: `${c.id}-mat-1`,
        title: `${c.title} — Lesson Notes`,
        type: 'pdf',
        url: 'https://welearn-app-ehjs.onrender.com/api/v1/health',
        duration: 'PDF · 2.4 MB',
        createdAt: new Date().toISOString(),
      },
    ],
  })),
  students: [
    {
      id: 'stu-maya',
      name: 'Maya Lindqvist',
      firstName: 'Maya',
      initials: 'ML',
      email: 'maya@welearn.example',
      password: 'WeLearn@2026',
      batch: 'Cohort 2026',
      active: true,
      createdAt: new Date().toISOString(),
    },
  ],
  quiz: structuredClone(seedQuizQuestions),
  badges: structuredClone(seedBadges),
  certificate: structuredClone(seedCertificate),
  questions: structuredClone(seedQuestions),
};

export function getMode() {
  return isFirebaseConnected ? 'firebase' : 'local-demo';
}

export async function getProfile() {
  if (isFirebaseConnected && db) {
    const snap = await db.collection('users').doc(seedUser.id).get();
    if (snap.exists) return snap.data();
  }
  return mem.user;
}

export async function updateProfile(patch) {
  mem.user = {
    ...mem.user,
    ...patch,
    notifications: {
      ...mem.user.notifications,
      ...(patch.notifications || {}),
    },
  };
  if (isFirebaseConnected && db) {
    await db.collection('users').doc(seedUser.id).set(mem.user, { merge: true });
  }
  return mem.user;
}

export async function getSessions() {
  if (isFirebaseConnected && db) {
    const snap = await db.collection('users').doc(seedUser.id).collection('sessions').get();
    if (!snap.empty) return snap.docs.map((d) => ({ id: d.id, ...d.data() }));
  }
  return mem.sessions;
}

export async function revokeSession(sessionId) {
  mem.sessions = mem.sessions.filter((s) => s.id !== sessionId || s.isCurrent);
  if (isFirebaseConnected && db) {
    await db
      .collection('users')
      .doc(seedUser.id)
      .collection('sessions')
      .doc(sessionId)
      .delete();
  }
  return mem.sessions;
}

export async function revokeOtherSessions() {
  mem.sessions = mem.sessions.filter((s) => s.isCurrent);
  if (isFirebaseConnected && db) {
    const col = db.collection('users').doc(seedUser.id).collection('sessions');
    const snap = await col.where('isCurrent', '==', false).get();
    const batch = db.batch();
    snap.docs.forEach((d) => batch.delete(d.ref));
    await batch.commit();
  }
  return mem.sessions;
}

export async function getCourses({ category, query } = {}) {
  let list = mem.courses;
  if (isFirebaseConnected && db) {
    const snap = await db.collection('courses').get();
    if (!snap.empty) {
      list = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    }
  }
  if (category && category !== 'All') {
    list = list.filter((c) => c.category.toLowerCase() === category.toLowerCase());
  }
  if (query) {
    const q = query.toLowerCase();
    list = list.filter(
      (c) =>
        c.title.toLowerCase().includes(q) ||
        c.category.toLowerCase().includes(q) ||
        c.instructor.name.toLowerCase().includes(q)
    );
  }
  return list;
}

export async function getCourseById(id) {
  if (isFirebaseConnected && db) {
    const snap = await db.collection('courses').doc(id).get();
    if (snap.exists) return { id: snap.id, ...snap.data() };
  }
  return mem.courses.find((c) => c.id === id) || null;
}

export async function toggleCourseSave(id) {
  const course = mem.courses.find((c) => c.id === id);
  if (!course) return null;
  course.saved = !course.saved;
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(id).set({ saved: course.saved }, { merge: true });
  }
  return course;
}

export async function createCourse(payload) {
  const id = (payload.title || 'course')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '') + '-' + Date.now().toString(36).slice(-4);
  const instructorName = payload.instructorName || 'WeLearn Mentor';
  const parts = instructorName.trim().split(/\s+/);
  const initials = parts.length >= 2
    ? (parts[0][0] + parts[1][0]).toUpperCase()
    : instructorName.slice(0, 2).toUpperCase();
  const course = {
    id,
    title: payload.title,
    subtitle: payload.subtitle || 'Practical lessons designed for daily momentum.',
    category: payload.category || 'Design',
    level: payload.level || 'Beginner',
    durationLabel: payload.durationLabel || '3 h',
    rating: Number(payload.rating) || 4.8,
    ratingCount: 1,
    instructor: {
      name: instructorName,
      initials,
      role: payload.instructorRole || 'Instructor',
      bio: 'WeLearn educator focused on clear, hands-on lessons.',
    },
    artStyle: payload.artStyle || 'research',
    featured: Boolean(payload.featured),
    enrolled: false,
    completed: false,
    saved: false,
    offline: false,
    offlineSizeMb: 120,
    totalLessons: Number(payload.totalLessons) || 6,
    completedLessons: 0,
    nextLessonTitle: 'Get started',
    nextLessonDuration: '5 min',
    lessons: [
      { id: `${id}-l1`, title: 'Get started', duration: '5 min', completed: false, current: true },
    ],
  };
  mem.courses.unshift(course);
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(id).set(course);
  }
  return course;
}

export async function deleteCourse(id) {
  const before = mem.courses.length;
  mem.courses = mem.courses.filter((c) => c.id !== id);
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(id).delete();
  }
  return mem.courses.length < before;
}

export async function toggleQuestionSolved(id) {
  const q = mem.questions.find((item) => item.id === id);
  if (!q) return null;
  q.solved = !q.solved;
  if (isFirebaseConnected && db) {
    await db.collection('questions').doc(id).set({ solved: q.solved }, { merge: true });
  }
  return q;
}

export async function deleteQuestion(id) {
  const before = mem.questions.length;
  mem.questions = mem.questions.filter((item) => item.id !== id);
  if (isFirebaseConnected && db) {
    await db.collection('questions').doc(id).delete();
  }
  return mem.questions.length < before;
}

function makeInitials(name) {
  const parts = String(name || 'WL').trim().split(/\s+/);
  return parts.length >= 2
    ? (parts[0][0] + parts[1][0]).toUpperCase()
    : parts[0].slice(0, 2).toUpperCase();
}

export async function getStudents() {
  if (isFirebaseConnected && db) {
    const snap = await db.collection('students').get();
    if (!snap.empty) {
      return snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    }
  }
  return mem.students;
}

export async function createStudent({ name, email, password, batch }) {
  const cleanEmail = String(email).trim().toLowerCase();
  const existing = mem.students.find((s) => s.email.toLowerCase() === cleanEmail);
  const firstName = String(name || 'Learner').trim().split(/\s+/)[0];
  const student = {
    id: existing?.id || `stu-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 6)}`,
    name: String(name || 'Learner').trim(),
    firstName,
    initials: makeInitials(name),
    email: cleanEmail,
    password: String(password || 'WeLearn@2026'),
    batch: String(batch || 'General').trim(),
    active: true,
    createdAt: new Date().toISOString(),
  };
  if (existing) {
    Object.assign(existing, student);
  } else {
    mem.students.unshift(student);
  }
  if (isFirebaseConnected && db) {
    await db.collection('students').doc(student.id).set(student);
  }
  return student;
}

export async function createStudentsBulk(rows = []) {
  const created = [];
  for (const row of rows) {
    if (!row?.email || !row?.name) continue;
    created.push(await createStudent(row));
  }
  return created;
}

export async function deleteStudent(id) {
  const before = mem.students.length;
  mem.students = mem.students.filter((s) => s.id !== id);
  if (isFirebaseConnected && db) {
    await db.collection('students').doc(id).delete();
  }
  return mem.students.length < before;
}

export async function authenticateStudent(email, password) {
  const cleanEmail = String(email || '').trim().toLowerCase();
  const list = await getStudents();
  const found = list.find((s) => s.email.toLowerCase() === cleanEmail);
  if (found && found.password === password) {
    const { password: _, ...safe } = found;
    return {
      ...mem.user,
      ...safe,
    };
  }
  return null;
}

export async function addCourseMaterial(courseId, { title, type, url, duration }) {
  const course = mem.courses.find((c) => c.id === courseId);
  if (!course) return null;
  if (!course.materials) course.materials = [];
  const mat = {
    id: `mat-${Date.now().toString(36)}`,
    title: String(title || 'Untitled Material').trim(),
    type: type || 'video', // 'video' | 'pdf' | 'note' | 'link'
    url: String(url || '').trim(),
    duration: String(duration || (type === 'video' ? 'Video' : 'Material')).trim(),
    createdAt: new Date().toISOString(),
  };
  course.materials.unshift(mat);
  if (type === 'video') {
    if (!course.lessons) course.lessons = [];
    course.lessons.push({
      id: mat.id,
      title: mat.title,
      duration: mat.duration,
      completed: false,
      videoUrl: mat.url,
    });
    course.totalLessons = course.lessons.length;
  }
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(courseId).set(course, { merge: true });
  }
  return course;
}

export async function deleteCourseMaterial(courseId, materialId) {
  const course = mem.courses.find((c) => c.id === courseId);
  if (!course) return null;
  course.materials = (course.materials || []).filter((m) => m.id !== materialId);
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(courseId).set(course, { merge: true });
  }
  return course;
}

export async function enrollCourse(id) {
  const course = mem.courses.find((c) => c.id === id);
  if (!course) return null;
  course.enrolled = true;
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(id).set({ enrolled: true }, { merge: true });
  }
  return course;
}

export async function completeLesson(courseId, lessonId) {
  const course = mem.courses.find((c) => c.id === courseId);
  if (!course) return null;
  if (lessonId) {
    const lesson = course.lessons?.find((l) => l.id === lessonId);
    if (lesson && !lesson.completed) {
      lesson.completed = true;
      lesson.current = false;
    }
  }
  if (course.completedLessons < course.totalLessons) {
    course.completedLessons += 1;
    mem.user.totalWeeklyMinutes += 5;
    mem.user.weeklyMinutes[5] = (mem.user.weeklyMinutes[5] || 0) + 5;
  }
  if (course.completedLessons >= course.totalLessons) {
    course.completed = true;
    course.nextLessonTitle = 'Completed';
  }
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(courseId).set(course, { merge: true });
    await db.collection('users').doc(seedUser.id).set(mem.user, { merge: true });
  }
  return { course, user: mem.user };
}

export async function submitQuizResult({ score, total }) {
  mem.user.lastQuizScore = score;
  mem.user.lastQuizTotal = total;
  mem.user.totalWeeklyMinutes += 4;
  if (isFirebaseConnected && db) {
    await db.collection('users').doc(seedUser.id).set(mem.user, { merge: true });
  }
  return { score, total, saved: true };
}

export async function removeOfflineDownload(id) {
  const course = mem.courses.find((c) => c.id === id);
  if (!course) return null;
  course.offline = false;
  if (isFirebaseConnected && db) {
    await db.collection('courses').doc(id).set({ offline: false }, { merge: true });
  }
  return course;
}

export async function getQuiz() {
  return mem.quiz;
}

export async function getProgressSummary() {
  const user = await getProfile();
  const courses = await getCourses();
  return {
    totalWeeklyMinutes: user.totalWeeklyMinutes,
    weeklyMinutes: user.weeklyMinutes,
    streakDays: user.streakDays,
    streakWeek: user.streakWeek,
    milestones: courses
      .filter((c) => c.enrolled)
      .map((c) => ({
        courseId: c.id,
        title: c.title,
        completedLessons: c.completedLessons,
        totalLessons: c.totalLessons,
        percent: Math.round((c.completedLessons / c.totalLessons) * 100),
      })),
    badges: mem.badges,
    certificate: mem.certificate,
  };
}

export async function getQuestions(filter = 'all') {
  let list = mem.questions;
  if (isFirebaseConnected && db) {
    const snap = await db.collection('questions').orderBy('createdAt', 'desc').get();
    if (!snap.empty) {
      list = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    }
  }
  if (filter === 'unanswered') {
    list = list.filter((q) => !q.solved && (q.replies?.length || 0) === 0);
  } else if (filter === 'my_courses') {
    const enrolledIds = new Set(mem.courses.filter((c) => c.enrolled).map((c) => c.id));
    list = list.filter((q) => enrolledIds.has(q.courseId));
  }
  return list;
}

export async function createQuestion({ title, body, context, courseId }) {
  const user = await getProfile();
  const question = {
    id: `comm-${Date.now()}`,
    authorName: user.name,
    authorInitials: user.initials,
    authorColor: 'coral',
    timeAgo: 'Just now',
    title,
    body: body || '',
    context: context || 'User Research That Ships · Group notes into themes',
    upvotes: 1,
    upvoted: true,
    solved: false,
    courseId: courseId || 'user-research-that-ships',
    replies: [],
    createdAt: new Date().toISOString(),
  };
  mem.questions.unshift(question);
  if (isFirebaseConnected && db) {
    await db.collection('questions').doc(question.id).set(question);
  }
  return question;
}

export async function toggleQuestionUpvote(id) {
  const q = mem.questions.find((item) => item.id === id);
  if (!q) return null;
  q.upvoted = !q.upvoted;
  q.upvotes += q.upvoted ? 1 : -1;
  if (isFirebaseConnected && db) {
    await db.collection('questions').doc(id).set({ upvotes: q.upvotes }, { merge: true });
  }
  return q;
}

export async function addReply(questionId, body) {
  const q = mem.questions.find((item) => item.id === questionId);
  if (!q) return null;
  const user = await getProfile();
  const reply = {
    id: `rep-${Date.now()}`,
    authorName: user.name,
    authorInitials: user.initials,
    authorColor: 'cobalt',
    isMentor: false,
    timeAgo: 'Just now',
    body,
    upvotes: 0,
    upvoted: false,
  };
  q.replies.push(reply);
  if (isFirebaseConnected && db) {
    await db
      .collection('questions')
      .doc(questionId)
      .collection('replies')
      .doc(reply.id)
      .set(reply);
  }
  return q;
}
