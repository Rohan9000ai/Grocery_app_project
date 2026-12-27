// ONE-TIME script to create the very first admin.
// (setAdminRole needs an admin to call it, so the first one is made here.)
//
// Usage (from the functions folder):
//   node scripts/makeFirstAdmin.js your-email@example.com
//
// It needs functions/service-account.json (see the steps in the lesson).
// That file is private and is already ignored by .gitignore.

const admin = require("firebase-admin");
const serviceAccount = require("../service-account.json");

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });

async function main() {
  const email = process.argv[2];
  if (!email) {
    console.error("Usage: node scripts/makeFirstAdmin.js <email>");
    process.exit(1);
  }

  const user = await admin.auth().getUserByEmail(email.trim().toLowerCase());

  await admin.auth().setCustomUserClaims(user.uid, { admin: true });
  await admin
    .firestore()
    .doc(`users/${user.uid}`)
    .set({ role: "admin" }, { merge: true });

  console.log(`Done: ${email} (uid ${user.uid}) is now an admin.`);
  console.log("Log out and log in again in the app to get the new claim.");
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});