import { getApps, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore } from "firebase-admin/firestore";

// Connect the Admin SDK to our project, only once.
// The Admin SDK has full power: it ignores security rules.
if (getApps().length === 0) {
  initializeApp();
}

export const db = getFirestore();
export const adminAuth = getAuth();
export { FieldValue };

// Collection names. They mirror lib/core/constants/firestore_paths.dart.
export const USERS = "users";