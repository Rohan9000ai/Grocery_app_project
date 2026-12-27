import { UserRecord } from "firebase-admin/auth";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { adminAuth, db, USERS } from "../utils/firestore";
import { logger } from "../utils/logger";

// Callable function: the app calls it by name.
// Input:  { email: "someone@mail.com", makeAdmin: true or false }
// Only an existing admin can call it.
export const setAdminRole = onCall({ region: "us-central1" }, async (request) => {
  // 1. The caller must be logged in.
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Please log in first.");
  }

  // 2. The caller must be an admin. Firebase verified this token for us,
  //    so the app cannot fake it.
  if (request.auth.token.admin !== true) {
    throw new HttpsError("permission-denied", "Only admins can change roles.");
  }

  // 3. Check the input. Never trust data sent from the app.
  const data = request.data as { email?: unknown; makeAdmin?: unknown };
  const email =
    typeof data.email === "string" ? data.email.trim().toLowerCase() : "";
  const makeAdmin = data.makeAdmin;

  if (email === "" || typeof makeAdmin !== "boolean") {
    throw new HttpsError(
      "invalid-argument",
      "Send an email and makeAdmin (true or false)."
    );
  }

  // 4. Find the account of that email.
  let target: UserRecord;
  try {
    target = await adminAuth.getUserByEmail(email);
  } catch (error) {
    if ((error as { code?: string }).code === "auth/user-not-found") {
      throw new HttpsError("not-found", "No account with that email.");
    }
    throw error;
  }

  // 5. An admin cannot remove their own access (avoids locking everyone out).
  if (target.uid === request.auth.uid && !makeAdmin) {
    throw new HttpsError(
      "failed-precondition",
      "You cannot remove your own admin access."
    );
  }

  // 6. Set or remove the "admin" claim. Other claims are kept.
  const claims: Record<string, unknown> = { ...(target.customClaims ?? {}) };
  if (makeAdmin) {
    claims.admin = true;
  } else {
    delete claims.admin;
  }
  await adminAuth.setCustomUserClaims(target.uid, claims);

  // 7. Keep the "role" field in the user document in step with the claim.
  const role = makeAdmin ? "admin" : "customer";
  await db.collection(USERS).doc(target.uid).set({ role }, { merge: true });

  // 8. When removing admin, force a fresh login so the old token cannot
  //    be refreshed with admin power.
  if (!makeAdmin) {
    await adminAuth.revokeRefreshTokens(target.uid);
  }

  logger.info("Role changed", { by: request.auth.uid, target: target.uid, role });
  return { uid: target.uid, role };
});