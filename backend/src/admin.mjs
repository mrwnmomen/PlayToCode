// Run only from a trusted administrator shell. Never exposed as a client endpoint.
import {initializeApp} from 'firebase-admin/app';import {getAuth} from 'firebase-admin/auth';import {getFirestore} from 'firebase-admin/firestore';
const [projectId,email]=process.argv.slice(2);if(!projectId||!email)throw Error('Usage: node src/admin.mjs PROJECT_ID INSTRUCTOR_EMAIL');
initializeApp({projectId});const user=await getAuth().getUserByEmail(email);const ref=getFirestore().doc(`profiles/${user.uid}`);if(!(await ref.get()).exists)throw Error('The instructor must create an account in the app first.');await ref.update({role:'instructor'});console.log('Instructor role granted to the specified account.');
