import { initializeApp } from "firebase/app";
import { getAuth, setPersistence, browserLocalPersistence } from "firebase/auth";
import { getFirestore } from "firebase/firestore";

const firebaseConfig = {
  apiKey: "AIzaSyAzLpuZKHCyFODXXX4Hcg8AEFe5krSAsjI",
  authDomain: "cet-college-predictor.firebaseapp.com",
  projectId: "cet-college-predictor",
  storageBucket: "cet-college-predictor.firebasestorage.app",
  messagingSenderId: "20946318661",
  appId: "1:20946318661:web:3728978296b57d3160ba2c",
  measurementId: "G-E89G4WEGPM"
};

const app = initializeApp(firebaseConfig);

// Initialize auth with localStorage persistence to survive browser restrictions
// This ensures authentication state survives even when sessionStorage is cleared
export const auth = getAuth(app);
setPersistence(auth, browserLocalPersistence).catch((error) => {
  console.warn("Failed to set auth persistence:", error);
});

export const db = getFirestore(app);
