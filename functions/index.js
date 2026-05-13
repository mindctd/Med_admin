const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.notifyUpcomingQueue = functions.firestore
  .document("queues/{queueId}")
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();

    // เช็คเฉพาะตอน status เปลี่ยนเป็น inprogress
    if (before.status === after.status) return null;
    if (after.status !== "inprogress") return null;

    const currentIndex = after.queueIndex;
    const targetIndex = currentIndex + 3;

    // หาคิวที่อีก 3 คิว
    const snapshot = await admin.firestore()
      .collection("queues")
      .where("queueIndex", "==", targetIndex)
      .where("status", "==", "waiting")
      .get();

    if (snapshot.empty) return null;

    const targetQueue = snapshot.docs[0].data();
    const fcmToken = targetQueue.fcmToken;

    if (!fcmToken) return null;

    // ส่ง noti
    await admin.messaging().send({
      token: fcmToken,
      notification: {
        title: "ใกล้ถึงคิวของคุณแล้ว!",
        body: `คิว ${targetQueue.queueNumber} อีก 3 คิวจะถึงคุณแล้ว`,
      },
    });

    return null;
  });