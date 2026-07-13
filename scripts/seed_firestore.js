/**
 * Standalone Node seeder (alternative to the in-app dev button).
 * Usage:
 *   1) Download a service-account key from Firebase console.
 *   2) npm i firebase-admin
 *   3) GOOGLE_APPLICATION_CREDENTIALS=./serviceAccount.json node scripts/seed_firestore.js
 */
const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

async function main() {
  const campaigns = [
    { id: "groww", brandName: "Groww", title: "Groww Per Click Campaign", type: "paid", payout: 5000, freeProduct: false, inPassRequired: true, minFollowers: 1000, deliverables: ["1 Reel"], location: "PAN India" },
    { id: "frenchtrendz", brandName: "French Trendz", title: "French Trendz Apparel", type: "barter", payout: 600, freeProduct: true, inPassRequired: true, minFollowers: 1000, deliverables: ["2 Reels"], location: "PAN India" },
    { id: "dellsecure", brandName: "Dell Secure", title: "Secure Your Assets", type: "paid", payout: 500, freeProduct: false, inPassRequired: true, minFollowers: 1000, deliverables: ["1 Story"], location: "PAN India" },
    { id: "reducarb", brandName: "Reducarb", title: "Reducarb Promotion", type: "barter", payout: 2000, freeProduct: true, inPassRequired: true, minFollowers: 1000, deliverables: ["2 Reels"], location: "PAN India" },
  ];
  for (const c of campaigns) {
    const { id, ...rest } = c;
    await db.collection("campaigns").doc(id).set({ ...rest, createdAt: admin.firestore.FieldValue.serverTimestamp() });
  }

  const tips = [
    ["Why Are Reels Skipped?", "tips"], ["Gifting Product But No Content?", "tips"],
    ["Choose Brand For Your Niche", "tips"], ["The Ignored Comments That Kill Engagement", "inhacks"],
    ["Power Of Post Analysis", "inhacks"], ["The Ignored Post Timing That Hurts Reach", "inhacks"],
  ];
  for (let i = 0; i < tips.length; i++) {
    await db.collection("tips").doc(`tip_${i}`).set({ title: tips[i][0], section: tips[i][1], thumbnail: "", videoUrl: "" });
  }

  for (const [i, t] of ["Boom Shaka", "Prende La Fiesta", "Bairi"].entries()) {
    await db.collection("trending_audio").doc(`audio_${i}`).set({ title: t, cover: "" });
  }

  await db.collection("inpass_plans").doc("lite").set({
    tier: "lite", title: "Lite", price: 0, period: "month",
    highlights: ["Lesser Views", "Slower follower growth"],
    features: [
      { label: "Basic Auto-DMs", included: true, tag: "Safest" },
      { label: "AI Studio (limited tokens)", included: true },
      { label: "My Influence", included: true },
      { label: "Only Barter Campaigns", subLabel: "Minimum 1K followers & 50% ER", included: true },
      { label: "No Paid Campaigns", included: false },
      { label: "No Auto-Dms Pro", included: false },
      { label: "No access to upcoming features", included: false },
    ],
  });
  await db.collection("inpass_plans").doc("pro").set({
    tier: "pro", title: "Pro", price: 1999, period: "year", strikePrice: 5988, badge: "Best Value",
    highlights: ["More followers", "More engagement"],
    features: [
      { label: "Auto-Dms Pro", included: true, tag: "Safest" },
      { label: "AI Studio", included: true },
      { label: "My Influence", included: true },
      { label: "Priority Support", included: true },
      { label: "All upcoming features", included: true },
      { label: "Paid & Barter Campaigns", subLabel: "Minimum 1K followers", included: true },
    ],
  });

  console.log("✅ Seed complete");
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
