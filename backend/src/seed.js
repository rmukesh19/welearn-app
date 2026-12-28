import { db, isFirebaseConnected } from './firebase.js';
import {
  seedUser,
  seedSessions,
  seedCourses,
  seedCertificate,
  seedQuestions,
} from './seedData.js';

async function seedFirestore() {
  if (!isFirebaseConnected || !db) {
    console.error(
      'Cannot seed Firestore: configure serviceAccountKey.json or FIREBASE_* env vars first.'
    );
    process.exit(1);
  }

  console.log('Seeding WeLearn data to Firestore...');
  await db.collection('users').doc(seedUser.id).set(seedUser);

  for (const session of seedSessions) {
    await db
      .collection('users')
      .doc(seedUser.id)
      .collection('sessions')
      .doc(session.id)
      .set(session);
  }

  for (const course of seedCourses) {
    await db.collection('courses').doc(course.id).set(course);
  }

  await db.collection('certificates').doc(seedCertificate.id).set(seedCertificate);

  for (const question of seedQuestions) {
    const { replies, ...qData } = question;
    await db
      .collection('questions')
      .doc(question.id)
      .set({ ...qData, createdAt: new Date().toISOString() });
    for (const reply of replies || []) {
      await db
        .collection('questions')
        .doc(question.id)
        .collection('replies')
        .doc(reply.id)
        .set(reply);
    }
  }

  console.log('Firestore seed complete!');
  process.exit(0);
}

seedFirestore();
