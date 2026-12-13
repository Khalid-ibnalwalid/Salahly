process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080';
process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';
const { getAuth } = require('firebase-admin/auth');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue, GeoPoint } = require('firebase-admin/firestore');
const geohash = require('ngeohash');

initializeApp({ projectId: 'salahly-cd823' });
const db = getFirestore();
const now = FieldValue.serverTimestamp();
const gp = (lat, lng) => new GeoPoint(lat, lng);
const hash = (lat, lng) => geohash.encode(lat, lng, 9);

const techs = [
  { uid: 'tech1', name: 'محمود السيد', phone: '+201000000001', specialties: ['plumbing'], lat: 29.9602, lng: 31.2569 },
  { uid: 'tech2', name: 'خالد حسن',    phone: '+201000000002', specialties: ['electricity'], lat: 29.9650, lng: 31.2600 },
  { uid: 'tech3', name: 'سامي عادل',   phone: '+201000000003', specialties: ['plumbing', 'painting'], lat: 29.9700, lng: 31.2500 },
];

async function main() {
  for (const t of techs) {
    await getAuth().createUser({ uid: t.uid, phoneNumber: t.phone }).catch(() => {});
    await db.doc(`users/${t.uid}`).set({
      name: t.name, phone: t.phone, role: 'technician', photoUrl: null, fcmToken: null, createdAt: now,
    });
    await db.doc(`technicians/${t.uid}`).set({
      specialties: t.specialties, isOnline: true,
      location: gp(t.lat, t.lng), geohash: hash(t.lat, t.lng), locationUpdatedAt: now,
      ratingAvg: 0, ratingCount: 0, completedJobs: 0, yearsExperience: 5, activeRequestId: null,
    });
  }

  await getAuth().createUser({ uid: 'cust1', phoneNumber: '+201000000010' }).catch(() => {});
  await db.doc('users/cust1').set({
    name: 'أحمد علي', phone: '+201000000010', role: 'customer', photoUrl: null, fcmToken: null, createdAt: now,
  });

  await db.doc('requests/req1').set({
    customerId: 'cust1', customerName: 'أحمد علي', customerPhone: '+201000000010',
    serviceType: 'plumbing', problemType: 'leak', description: 'تسريب تحت حوض المطبخ', photoUrls: [],
    location: gp(29.9610, 31.2575), geohash: hash(29.9610, 31.2575),
    address: { text: '12 شارع 9، المعادي', floor: '3', apartment: '12' },
    scheduledAt: null, status: 'pending',
    candidateIds: ['tech1', 'tech3'], declinedBy: [],
    technicianId: null, offeredPrice: null, finalPrice: null, reviewed: false,
    createdAt: now,
  });
  console.log('seed done');
}
main().then(() => process.exit(0));