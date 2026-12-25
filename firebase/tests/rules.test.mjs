// Attacks the Firestore rules in the emulator as a normal user would.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { Bytes, collection, collectionGroup, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, Timestamp } from 'firebase/firestore';
import { readFileSync } from 'node:fs';

const env = await initializeTestEnvironment({ projectId: 'demo-hafizamda', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
const [a, b, nobody] = [env.authenticatedContext('A').firestore(), env.authenticatedContext('B').firestore(), env.unauthenticatedContext().firestore()];
const copy = (more = {}, size = 100) => ({ v: 1, data: Bytes.fromUint8Array(new Uint8Array(size)), at: serverTimestamp(), ...more });
const report = (more = {}) => ({ reason: 'meaning', at: serverTimestamp(), ...more });

await assertSucceeds(getDoc(doc(a, 'users/A')));
await assertSucceeds(setDoc(doc(a, 'users/A'), copy()));
await assertSucceeds(setDoc(doc(a, 'users/A'), copy({}, 600000)));
await assertSucceeds(setDoc(doc(a, 'users/A/reports/12'), report()));

for (const db of [b, nobody]) {
  await assertFails(getDoc(doc(db, 'users/A')));
  await assertFails(setDoc(doc(db, 'users/A'), copy()));
  await assertFails(deleteDoc(doc(db, 'users/A')));
  await assertFails(getDocs(collection(db, 'users/A/reports')));
  await assertFails(setDoc(doc(db, 'users/A/reports/13'), report()));
  await assertFails(getDocs(collection(db, 'users')));
  await assertFails(getDocs(collectionGroup(db, 'reports')));
  await assertFails(setDoc(doc(db, 'other/x'), { x: 1 }));
}
await assertFails(getDocs(collection(a, 'users')));
for (const bad of [copy({}, 700001), copy({ v: 2 }), copy({ more: 1 }), copy({ data: 'text' }), copy({ at: Timestamp.fromMillis(0) }), { v: 1 }]) await assertFails(setDoc(doc(a, 'users/A'), bad));
for (const [id, bad] of [['0', report()], ['x', report()], ['123456', report()], ['14', report({ reason: 'x'.repeat(21) })], ['14', report({ mail: 'x' })], ['14', report({ at: Timestamp.fromMillis(0) })]]) await assertFails(setDoc(doc(a, `users/A/reports/${id}`), bad));

await assertSucceeds(getDocs(collection(a, 'users/A/reports')));
await assertSucceeds(deleteDoc(doc(a, 'users/A/reports/12')));
await assertSucceeds(deleteDoc(doc(a, 'users/A')));
await env.cleanup();
console.log('firestore rules ok');
