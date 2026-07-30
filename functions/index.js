// Cloud Function: sends a Firebase Cloud Messaging push to the "all_users"
// topic. This is the one piece of server-side code the admin dashboard
// needs — it holds the credentials that let it call Firebase's messaging
// API, which can't be done safely from a public static site.
//
// Deploy this via the Google Cloud Console website (no CLI) — see the
// "Push notifications" section in docs/README.md for the exact steps.
//
// After deploying, set the SEND_SECRET environment variable (Console →
// your function → Edit → Runtime, build, connections and security settings
// → Runtime environment variables) to a long random string, and put the
// same value in docs/notification-config.js so only your dashboard can
// trigger a send.

const admin = require("firebase-admin");
admin.initializeApp();

exports.sendNotification = async (req, res) => {
  // Allow the dashboard (a different origin) to call this function.
  res.set("Access-Control-Allow-Origin", "*");
  res.set("Access-Control-Allow-Methods", "POST");
  res.set("Access-Control-Allow-Headers", "Content-Type, X-Send-Secret");

  if (req.method === "OPTIONS") {
    res.status(204).send("");
    return;
  }

  if (req.method !== "POST") {
    res.status(405).json({ error: "Use POST." });
    return;
  }

  const expectedSecret = process.env.SEND_SECRET;
  if (!expectedSecret) {
    res.status(500).json({ error: "SEND_SECRET is not configured on the function." });
    return;
  }
  if (req.get("X-Send-Secret") !== expectedSecret) {
    res.status(401).json({ error: "Invalid or missing secret." });
    return;
  }

  const title = (req.body?.title || "").trim();
  const body = (req.body?.body || "").trim();
  const link = (req.body?.link || "").trim();

  if (!title || !body) {
    res.status(400).json({ error: "title and body are required." });
    return;
  }

  try {
    const messageId = await admin.messaging().send({
      topic: "all_users",
      notification: { title, body },
      data: link ? { link } : {},
    });
    res.status(200).json({ ok: true, messageId });
  } catch (error) {
    console.error("Failed to send notification:", error);
    res.status(500).json({ error: error.message || "Failed to send." });
  }
};
