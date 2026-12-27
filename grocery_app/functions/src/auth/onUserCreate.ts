import * as functionsV1 from "firebase-functions/v1";

import { db, FieldValue, USERS } from "../utils/firestore";
import { logger } from "../utils/logger";

// Runs on the server every time a new account is created.
// It makes sure a profile exists and the role is "customer".
//
// It does NOT set any custom claim. No claim means "not an admin".
// The "admin" claim is only added later by the setAdminRole function.
export const onUserCreate = functionsV1.auth.user().onCreate(async (user) => {
  const ref = db.collection(USERS).doc(user.uid);

  try {
    // create() fails if the document already exists, so we never overwrite.
    await ref.create({
      name: user.displayName ?? "",
      email: user.email ?? "",
      phone: user.phoneNumber ?? "",
      role: "customer",
      addresses: [],
      createdAt: FieldValue.serverTimestamp(),
    });
    logger.info("Created customer profile", { uid: user.uid });
  } catch (error) {
    // Code 6 = ALREADY_EXISTS: the app saved the profile first. That is fine.
    if ((error as { code?: number }).code === 6) {
      logger.info("Profile already exists", { uid: user.uid });
      return;
    }
    throw error;
  }
});