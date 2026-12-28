// Gives or removes admin access. Works on the free Spark plan.
//
// Usage (from the functions folder):
//   node scripts/makeFirstAdmin.js user@mail.com          -> make admin
//   node scripts/makeFirstAdmin.js user@mail.com remove   -> remove admin
//
// It needs functions/service-account.json (private, ignored by Git).

const admin = require("firebase-admin");
const serviceAccount = require("../service-account.json");

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });

async function main() {
  const email = process.argv[2];
  const remove = process.argv[3] === "remove";

  if (!email) {
    console.error("Usage: node scripts/makeFirstAdmin.js <email> [remove]");
    process.exit(1);
  }

  const user = await admin.auth().getUserByEmail(email.trim().toLowerCase());

  // Set or remove the "admin" claim, keeping any other claims.
  const claims = { ...(user.customClaims || {}) };
  if (remove) {
    delete claims.admin;
  } else {
    claims.admin = true;
  }
  await admin.auth().setCustomUserClaims(user.uid, claims);

  // Keep the "role" field in the user document in step with the claim.
  await admin
    .firestore()
    .doc(`users/${user.uid}`)
    .set({ role: remove ? "customer" : "admin" }, { merge: true });

  // When removing, force a fresh login so the old token cannot be refreshed.
  if (remove) {
    await admin.auth().revokeRefreshTokens(user.uid);
  }

  console.log(`Done: ${email} is now ${remove ? "a customer" : "an admin"}.`);
  console.log("They must log out and log in again to get the new token.");
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});