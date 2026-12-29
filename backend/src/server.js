import express from 'express';
import cors from 'cors';
import fs from 'node:fs';
import path from 'node:path';
import multer from 'multer';
import crypto from 'node:crypto';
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
  getStudents,
  createStudent,
  createStudentsBulk,
  deleteStudent,
  authenticateStudent,
  addCourseMaterial,
  deleteCourseMaterial,
} from './store.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const uploadsDir = path.resolve(__dirname, '../uploads');
fs.mkdirSync(uploadsDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadsDir),
  filename: (_req, file, cb) => {
    const safeName = file.originalname.replace(/[^a-zA-Z0-9._-]/g, '_');
    cb(null, `${Date.now()}-${safeName}`);
  },
});
const upload = multer({
  storage,
  limits: { fileSize: 100 * 1024 * 1024 }, // 100 MB max
});

const CRM_ADMIN_EMAIL = process.env.CRM_ADMIN_EMAIL || 'admin@welearn.example';
const CRM_ADMIN_PASSWORD = process.env.CRM_ADMIN_PASSWORD || 'Admin@2026';
const crmTokens = new Set();

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

// Serve the WeLearn Web CRM at /crm and uploaded videos/materials at /uploads
app.use('/crm', express.static(path.resolve(__dirname, '../../crm')));
app.use('/uploads', express.static(uploadsDir));

// CRM Admin Login
app.post('/api/v1/crm/login', (req, res) => {
  const { email, password } = req.body || {};
  if (
    String(email || '').trim().toLowerCase() === CRM_ADMIN_EMAIL.toLowerCase() &&
    String(password || '') === CRM_ADMIN_PASSWORD
  ) {
    const token = crypto.randomBytes(24).toString('hex');
    crmTokens.add(token);
    return res.json({
      token,
      admin: { email: CRM_ADMIN_EMAIL, name: 'WeLearn Admin', role: 'Admin' },
    });
  }
  return res.status(401).json({ error: 'Invalid admin email or password.' });
});

app.get('/api/v1/crm/me', (req, res) => {
  const authHeader = req.headers.authorization || '';
  const token = authHeader.replace(/^Bearer\s+/i, '');
  if (!token || !crmTokens.has(token)) {
    return res.status(401).json({ authenticated: false });
  }
  return res.json({
    authenticated: true,
    admin: { email: CRM_ADMIN_EMAIL, name: 'WeLearn Admin', role: 'Admin' },
  });
});

// File upload endpoint (videos, PDFs, notes, images)
app.post('/api/v1/upload', upload.single('file'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({ error: 'No file uploaded.' });
  }
  const publicUrl = `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}`;
  res.status(201).json({
    filename: req.file.filename,
    originalName: req.file.originalname,
    mimeType: req.file.mimetype,
    size: req.file.size,
    url: publicUrl,
  });
});

// Student accounts (created in CRM, used to login on mobile app)
app.get('/api/v1/students', async (_req, res) => {
  const list = await getStudents();
  res.json(list);
});

app.post('/api/v1/students', async (req, res) => {
  const schema = z.object({
    name: z.string().min(1),
    email: z.string().email(),
    password: z.string().min(6),
    batch: z.string().optional(),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'Name, valid email, and password (6+ chars) are required.' });
  }
  const student = await createStudent(parsed.data);
  res.status(201).json(student);
});

app.post('/api/v1/students/bulk', async (req, res) => {
  const rows = Array.isArray(req.body?.students) ? req.body.students : [];
  if (rows.length === 0) {
    return res.status(400).json({ error: 'No student rows provided.' });
  }
  const created = await createStudentsBulk(rows);
  res.status(201).json({ count: created.length, students: created });
});

app.delete('/api/v1/students/:id', async (req, res) => {
  const removed = await deleteStudent(req.params.id);
  if (!removed) return res.status(404).json({ error: 'Student not found' });
  res.json({ deleted: true, id: req.params.id });
});

// Course Videos & Learning Materials
app.post('/api/v1/courses/:id/materials', async (req, res) => {
  const schema = z.object({
    title: z.string().min(1),
    type: z.enum(['video', 'pdf', 'note', 'link']).default('video'),
    url: z.string().min(1),
    duration: z.string().optional(),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'Title, type, and URL are required.' });
  }
  const course = await addCourseMaterial(req.params.id, parsed.data);
  if (!course) return res.status(404).json({ error: 'Course not found' });
  res.status(201).json(course);
});

app.delete('/api/v1/courses/:id/materials/:materialId', async (req, res) => {
  const course = await deleteCourseMaterial(req.params.id, req.params.materialId);
  if (!course) return res.status(404).json({ error: 'Course not found' });
  res.json(course);
});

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

// Auth endpoints (validates CRM-uploaded student accounts)
app.post('/api/v1/auth/login', async (req, res) => {
  const schema = z.object({
    email: z.string().email(),
    password: z.string().min(6),
  });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({
      error: 'Please check your email format and password (6+ characters).',
      details: parsed.error.flatten(),
    });
  }
  const student = await authenticateStudent(parsed.data.email, parsed.data.password);
  if (!student) {
    return res.status(401).json({
      error: 'Invalid email or password. Ask your admin to create your student account in the CRM.',
    });
  }
  res.json({
    user: student,
    requiresOtp: student.twoStepEnabled,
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
