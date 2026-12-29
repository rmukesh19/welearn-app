import express from 'express';
import cors from 'cors';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';
import { auth as firebaseAuth, isFirebaseConnected } from './firebase.js';
import {
  getMode,
  getProfile,
  updateProfile,
  getSessions,
  revokeSession,
  revokeOtherSessions,
  getCourses,
  getCourseById,
  toggleCourseSave,
  createCourse,
  deleteCourse,
  enrollCourse,
  completeLesson,
  submitQuizResult,
  removeOfflineDownload,
  getQuiz,
  getProgressSummary,
  getQuestions,
  createQuestion,
  toggleQuestionUpvote,
  toggleQuestionSolved,
  deleteQuestion,
  addReply,
} from './store.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

// Serve the WeLearn Web CRM at /crm
app.use('/crm', express.static(path.resolve(__dirname, '../../crm')));

// Friendly API index for browser visits to / and /api/v1
const apiIndex = (req, res) => {
  res.json({
    service: 'welearn-backend',
    status: 'ok',
    databaseMode: getMode(),
    crmUrl: '/crm',
    endpoints: [
      '/api/v1/health',
      '/api/v1/courses',
      '/api/v1/profile',
      '/api/v1/questions',
      '/api/v1/progress',
      '/api/v1/quiz',
      '/api/v1/sessions',
    ],
  });
};
app.get('/', apiIndex);
app.get('/api/v1', apiIndex);

// Health & backend mode
app.get('/api/v1/health', (req, res) => {
  res.json({
    status: 'ok',
    service: 'welearn-backend',
    databaseMode: getMode(),
    timestamp: new Date().toISOString(),
  });
});

// Auth endpoints (demo / Firebase token bridge)
app.post('/api/v1/auth/login', async (req, res) => {
  const schema = z.object({
    email: z.string().email(),
    password: z.string().min(8),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({
      error: 'Please check your email format and password (8+ characters).',
      details: parsed.error.flatten(),
    });
  }
  const user = await getProfile();
  res.json({
    user,
    requiresOtp: user.twoStepEnabled,
    token: 'welearn-session-token',
  });
});

app.post('/api/v1/auth/register', async (req, res) => {
  const schema = z.object({
    email: z.string().email(),
    password: z.string().min(8),
    name: z.string().min(1).optional(),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'Invalid registration details.' });
  }
  const user = await updateProfile({
    email: parsed.data.email,
    name: parsed.data.name || 'Maya Lindqvist',
  });
  res.status(201).json({ user, token: 'welearn-session-token' });
});

app.post('/api/v1/auth/verify-otp', (req, res) => {
  const { code } = req.body || {};
  if (!code || String(code).length !== 6) {
    return res.status(400).json({ error: 'Enter a 6-digit verification code.' });
  }
  res.json({ verified: true });
});

app.post('/api/v1/auth/google', async (req, res) => {
  const { idToken, email, name } = req.body || {};
  try {
    if (isFirebaseConnected && firebaseAuth && idToken) {
      const decoded = await firebaseAuth.verifyIdToken(idToken);
      const user = await updateProfile({
        email: decoded.email || email || 'maya@welearn.example',
        name: decoded.name || name || 'WeLearn Learner',
      });
      return res.json({ user, uid: decoded.uid, verifiedBy: 'firebase' });
    }
    const user = await updateProfile({
      email: email || 'maya@welearn.example',
      name: name || 'Maya Lindqvist',
    });
    return res.json({ user, verifiedBy: 'local-demo' });
  } catch (err) {
    return res.status(401).json({ error: 'Invalid Google/Firebase ID token.', detail: err.message });
  }
});

app.post('/api/v1/auth/reset-password', (req, res) => {
  const { email } = req.body || {};
  if (!email || !String(email).includes('@')) {
    return res.status(400).json({ error: 'Enter a valid email address.' });
  }
  res.json({ sent: true, message: `Reset link sent to ${email}` });
});

// Profile & preferences
app.get('/api/v1/profile', async (req, res) => {
  res.json(await getProfile());
});

app.patch('/api/v1/profile', async (req, res) => {
  res.json(await updateProfile(req.body || {}));
});

// Security & active sessions
app.get('/api/v1/sessions', async (req, res) => {
  res.json(await getSessions());
});

app.delete('/api/v1/sessions/:id', async (req, res) => {
  res.json(await revokeSession(req.params.id));
});

app.post('/api/v1/sessions/sign-out-others', async (req, res) => {
  res.json(await revokeOtherSessions());
});

// Courses & lessons
app.get('/api/v1/courses', async (req, res) => {
  const { category, q } = req.query;
  res.json(await getCourses({ category, query: q }));
});

app.get('/api/v1/courses/:id', async (req, res) => {
  const course = await getCourseById(req.params.id);
  if (!course) return res.status(404).json({ error: 'Course not found' });
  res.json(course);
});

app.post('/api/v1/courses', async (req, res) => {
  const schema = z.object({
    title: z.string().min(2),
    subtitle: z.string().optional(),
    category: z.string().optional(),
    level: z.string().optional(),
    durationLabel: z.string().optional(),
    instructorName: z.string().optional(),
    totalLessons: z.number().optional(),
    artStyle: z.string().optional(),
    featured: z.boolean().optional(),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'Course title is required.' });
  }
  const created = await createCourse(parsed.data);
  res.status(201).json(created);
});

app.delete('/api/v1/courses/:id', async (req, res) => {
  const removed = await deleteCourse(req.params.id);
  if (!removed) return res.status(404).json({ error: 'Course not found' });
  res.json({ deleted: true, id: req.params.id });
});

app.post('/api/v1/courses/:id/save', async (req, res) => {
  const course = await toggleCourseSave(req.params.id);
  if (!course) return res.status(404).json({ error: 'Course not found' });
  res.json(course);
});

app.post('/api/v1/courses/:id/enroll', async (req, res) => {
  const course = await enrollCourse(req.params.id);
  if (!course) return res.status(404).json({ error: 'Course not found' });
  res.json(course);
});

app.post('/api/v1/courses/:id/complete-lesson', async (req, res) => {
  const result = await completeLesson(req.params.id, req.body?.lessonId);
  if (!result) return res.status(404).json({ error: 'Course not found' });
  res.json(result);
});

app.delete('/api/v1/downloads/:courseId', async (req, res) => {
  const course = await removeOfflineDownload(req.params.courseId);
  if (!course) return res.status(404).json({ error: 'Download not found' });
  res.json(course);
});

// Quiz
app.get('/api/v1/quiz', async (req, res) => {
  res.json(await getQuiz());
});

app.post('/api/v1/quiz/submit', async (req, res) => {
  const { score = 0, total = 0 } = req.body || {};
  res.json(await submitQuizResult({ score: Number(score), total: Number(total) }));
});

// Progress & certificates
app.get('/api/v1/progress', async (req, res) => {
  res.json(await getProgressSummary());
});

// Community Q&A
app.get('/api/v1/questions', async (req, res) => {
  res.json(await getQuestions(req.query.filter));
});

app.post('/api/v1/questions', async (req, res) => {
  const schema = z.object({
    title: z.string().min(3),
    body: z.string().optional(),
    context: z.string().optional(),
    courseId: z.string().optional(),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'Question title is required.' });
  }
  const created = await createQuestion(parsed.data);
  res.status(201).json(created);
});

app.post('/api/v1/questions/:id/upvote', async (req, res) => {
  const updated = await toggleQuestionUpvote(req.params.id);
  if (!updated) return res.status(404).json({ error: 'Question not found' });
  res.json(updated);
});

app.patch('/api/v1/questions/:id/solve', async (req, res) => {
  const updated = await toggleQuestionSolved(req.params.id);
  if (!updated) return res.status(404).json({ error: 'Question not found' });
  res.json(updated);
});

app.delete('/api/v1/questions/:id', async (req, res) => {
  const removed = await deleteQuestion(req.params.id);
  if (!removed) return res.status(404).json({ error: 'Question not found' });
  res.json({ deleted: true, id: req.params.id });
});

app.post('/api/v1/questions/:id/replies', async (req, res) => {
  const { body } = req.body || {};
  if (!body || !String(body).trim()) {
    return res.status(400).json({ error: 'Reply body is required.' });
  }
  const updated = await addReply(req.params.id, String(body).trim());
  if (!updated) return res.status(404).json({ error: 'Question not found' });
  res.json(updated);
});

app.listen(PORT, () => {
  console.log(`WeLearn API listening on http://localhost:${PORT} (mode: ${getMode()})`);
});
