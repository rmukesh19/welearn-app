import admin from 'firebase-admin';
import fs from 'node:fs';
import path from 'node:path';
import dotenv from 'dotenv';

dotenv.config();

let db = null;
let auth = null;
let isFirebaseConnected = false;

function initFirebase() {
  if (admin.apps.length > 0) {
    db = admin.firestore();
    auth = admin.auth();
    isFirebaseConnected = true;
    return;
  }

  try {
    const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
    const projectId = process.env.FIREBASE_PROJECT_ID;
    const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
    const privateKey = process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n');

    if (serviceAccountPath && fs.existsSync(path.resolve(serviceAccountPath))) {
      const serviceAccount = JSON.parse(
        fs.readFileSync(path.resolve(serviceAccountPath), 'utf8')
      );
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
      isFirebaseConnected = true;
    } else if (projectId && clientEmail && privateKey) {
      admin.initializeApp({
        credential: admin.credential.cert({ projectId, clientEmail, privateKey }),
      });
      isFirebaseConnected = true;
    } else if (process.env.FIRESTORE_EMULATOR_HOST) {
      admin.initializeApp({
        projectId: projectId || 'welearn-demo',
      });
      isFirebaseConnected = true;
    }

    if (isFirebaseConnected) {
      db = admin.firestore();
      auth = admin.auth();
      console.log('[Firebase] Connected to Firestore & Auth.');
    } else {
      console.log(
        '[Firebase] No credentials found. Running in local in-memory mode with WeLearn seed data. Add backend/.env or serviceAccountKey.json to connect Firebase.'
      );
    }
  } catch (err) {
    console.warn('[Firebase] Initialization skipped:', err.message);
    isFirebaseConnected = false;
  }
}

initFirebase();

export { admin, db, auth, isFirebaseConnected };
