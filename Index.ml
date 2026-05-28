import { useEffect, useState } from 'react';

// FIREBASE
import { initializeApp } from 'firebase/app';
import { getAnalytics } from 'firebase/analytics';

import {
  getDatabase,
  ref,
  set,
  onValue,
} from 'firebase/database';

import {
  getAuth,
  signInWithEmailAndPassword,
  onAuthStateChanged,
  signOut,
} from 'firebase/auth';

// ===============================
// FIREBASE CONFIG
// ===============================

const firebaseConfig = {
  apiKey: 'AIzaSyCC5FmmuOUuUf_5nhyC2z9B92qe52VP7Rs',
  authDomain: 'adimudacup.firebaseapp.com',
  projectId: 'adimudacup',
  storageBucket: 'adimudacup.firebasestorage.app',
  messagingSenderId: '828980825854',
  appId: '1:828980825854:web:2c3a94a45da8b3b91b1faf',
  measurementId: 'G-W6CKXEQS5B',
};

// ===============================
// INITIALIZE FIREBASE
// ===============================

const app = initializeApp(firebaseConfig);

const analytics = getAnalytics(app);

const database = getDatabase(app);

const auth = getAuth(app);

auth.languageCode = 'id';

window.addEventListener('online', () => {
  console.log('Internet Connected');
});

window.addEventListener('offline', () => {
  console.log('Internet Disconnected');
});

const connectedRef = ref(database, '.info/connected');

onValue(connectedRef, (snap) => {
  if (snap.val() === true) {
    console.log('Firebase Connected');
  }
});

export default function TournamentApp() {
  // ===============================
  // STATE
  // ===============================

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);

  const [isAdmin, setIsAdmin] = useState(false);

  const [loginError, setLoginError] = useState(false);

  const [screen, setScreen] = useState('login');

  const [currentPage, setCurrentPage] = useState('dashboard');

  // ===============================
  // AUTO LOGIN
  // ===============================

  useEffect(() => {
    onAuthStateChanged(auth, (user) => {
      if (user) {
        setIsAdmin(true);
        setScreen('dashboard');
      }
    });
  }, []);

  // ===============================
  // TEAM STATE
  // ===============================

  const [teams, setTeams] = useState(
    Array.from({ length: 32 }, (_, i) => ({
      id: i + 1,
      name: '',
    }))
  );

  // ===============================
  // FIREBASE LOAD
  // ===============================

  useEffect(() => {
    const teamsRef = ref(database, 'teams');

    onValue(teamsRef, (snapshot) => {
      const data = snapshot.val();

      if (data) {
        setTeams(data);
      }
    });
  }, []);

  // ===============================
  // UPDATE TEAM
  // ===============================

  const updateTeamName = (index, value) => {
    if (!isAdmin) return;

    const updatedTeams = [...teams];

    updatedTeams[index].name = value;

    setTeams(updatedTeams);

    set(ref(database, 'teams'), updatedTeams);
  };

  // ===============================
  // LOGIN
  // ===============================

  const handlePublicLogin = () => {
    setIsAdmin(false);
    setScreen('dashboard');
  };

  const handleAdminLogin = async () => {
    try {
      await signInWithEmailAndPassword(
        auth,
        email,
        password
      );

      setIsAdmin(true);
      setLoginError(false);
      setScreen('dashboard');

    } catch (error) {
      setLoginError(true);

      setTimeout(() => {
        setLoginError(false);
      }, 600);
    }
  };

  // ===============================
  // LOGOUT
  // ===============================

  const logoutAdmin = async () => {
    await signOut(auth);

    setIsAdmin(false);

    setScreen('login');
  };

  // ===============================
  // LOGIN SCREEN
  // ===============================

  if (screen === 'login') {
    return (
      <div className="min-h-screen bg-[#07111f] text-white flex items-center justify-center px-4 overflow-hidden relative">

        <div className="absolute inset-0 bg-gradient-to-br from-blue-500/20 via-transparent to-yellow-400/20" />

        <div className="absolute w-[450px] h-[450px] bg-blue-500/20 blur-3xl rounded-full -top-20 -left-20" />

        <div className="absolute w-[450px] h-[450px] bg-yellow-400/20 blur-3xl rounded-full -bottom-20 -right-20" />

        <div className="relative z-10 w-full max-w-md bg-white/5 border border-white/10 backdrop-blur-2xl rounded-[35px] p-8 shadow-2xl">

          <div className="text-center mb-10">

            <div className="w-28 h-28 mx-auto rounded-full bg-gradient-to-br from-yellow-400 to-yellow-600 flex items-center justify-center text-4xl font-black text-black shadow-2xl mb-6">
              🏐
            </div>

            <h1 className="text-4xl font-black leading-tight">
              ADIMUDA
              <span className="text-yellow-400"> TOURNAMENT </span>
              CUP 1
            </h1>

            <p className="text-gray-400 mt-4">
              Turnamen Bola Voli
            </p>

          </div>

          <div className="space-y-5">

            <button
              onClick={handlePublicLogin}
              className="w-full py-5 rounded-2xl bg-yellow-400 text-black text-lg font-black hover:scale-[1.02] transition"
            >
              Masuk Umum
            </button>

            <div className="bg-[#101b2d] border border-white/10 rounded-3xl p-5">

              <h3 className="text-xl font-black text-yellow-400 mb-4">
                Masuk Panitia
              </h3>

              <div className="space-y-4">

                <div
                  className={`border rounded-2xl px-5 py-4 ${
                    loginError
                      ? 'border-red-500 animate-pulse'
                      : 'border-white/10'
                  }`}
                >
                  <input
                    type="email"
                    placeholder="Email Admin"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    className="w-full bg-transparent outline-none"
                  />
                </div>

                <div
                  className={`flex items-center gap-3 border rounded-2xl px-5 py-4 ${
                    loginError
                      ? 'border-red-500 animate-pulse'
                      : 'border-white/10'
                  }`}
                >
                  <input
                    type={showPassword ? 'text' : 'password'}
                    placeholder="Password Admin"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    className="w-full bg-transparent outline-none"
                  />

                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="text-yellow-400 text-sm"
                  >
                    {showPassword ? 'Hide' : 'Show'}
                  </button>
                </div>

                <button
                  onClick={handleAdminLogin}
                  className="w-full py-4 rounded-2xl border border-yellow-400 text-yellow-400 font-black hover:bg-yellow-400 hover:text-black transition"
                >
                  Login Panitia
                </button>

              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  // ===============================
  // MAIN SCREEN
  // ===============================

  return (
    <div className="min-h-screen bg-[#07111f] text-white px-4 py-10 overflow-x-hidden">

      <div className="absolute inset-0 bg-gradient-to-br from-blue-500/10 via-transparent to-yellow-400/10 pointer-events-none" />

      <div className="relative z-10 max-w-6xl mx-auto">

        {/* HEADER */}

        <div className="text-center mb-12">

          <h1 className="text-5xl font-black">
            ADIMUDA TOURNAMENT CUP 1
          </h1>

          <p className="text-gray-400 mt-4 text-lg">
            Dashboard Tournament Voli
          </p>

        </div>

        {/* DASHBOARD */}

        {currentPage === 'dashboard' && (
          <div>

            <div className="grid md:grid-cols-2 gap-6">

              <button
                onClick={() => setCurrentPage('info')}
                className="bg-white/5 border border-white/10 rounded-3xl p-8 hover:border-yellow-400 transition text-left"
              >
                <div className="text-5xl mb-5">📢</div>

                <h3 className="text-2xl font-black text-yellow-400 mb-2">
                  Info Turnamen
                </h3>

                <p className="text-gray-400">
                  Informasi lengkap turnamen.
                </p>
              </button>

              <button
                onClick={() => setCurrentPage('teams')}
                className="bg-white/5 border border-white/10 rounded-3xl p-8 hover:border-yellow-400 transition text-left"
              >
                <div className="text-5xl mb-5">👥</div>

                <h3 className="text-2xl font-black text-yellow-400 mb-2">
                  Daftar Tim
                </h3>

                <p className="text-gray-400">
                  32 Tim Se-Magetan.
                </p>
              </button>

              <button
                onClick={() => setCurrentPage('bracket')}
                className="bg-white/5 border border-white/10 rounded-3xl p-8 hover:border-yellow-400 transition text-left"
              >
                <div className="text-5xl mb-5">🏆</div>

                <h3 className="text-2xl font-black text-yellow-400 mb-2">
                  Bagan
                </h3>

                <p className="text-gray-400">
                  Penyisihan sampai Final.
                </p>
              </button>

              <button
                onClick={() => setCurrentPage('alamat')}
                className="bg-white/5 border border-white/10 rounded-3xl p-8 hover:border-yellow-400 transition text-left"
              >
                <div className="text-5xl mb-5">📍</div>

                <h3 className="text-2xl font-black text-yellow-400 mb-2">
                  Alamat
                </h3>

                <p className="text-gray-400">
                  Lokasi turnamen.
                </p>
              </button>

            </div>

            <div className="mt-10 text-center">

              <button
                onClick={() => setCurrentPage('contact')}
                className="px-6 py-3 rounded-2xl bg-yellow-400 text-black font-black"
              >
                Kontak Person
              </button>

            </div>

          </div>
        )}

        {/* INFO */}

        {currentPage === 'info' && (
          <div className="max-w-4xl mx-auto bg-white/5 border border-white/10 rounded-3xl p-8">

            <h2 className="text-3xl font-black text-yellow-400 mb-6">
              Info Turnamen
            </h2>

            <p className="text-lg leading-9 text-gray-300">
              Turnamen Adimuda Ngadirejo Cup 1 akan dilaksanakan pada
              Tanggal 29 Juni 2026 sampai 19 Juli 2026.
              Berlokasi di Lapangan Ds. Ngadirejo Kec. Kawedanan,
              Magetan. Diikuti sebanyak 32 tim Se-Magetan,
              dengan aturan BON 2 untuk penyisihan dan BON 3
              untuk Semifinal dan Final.
            </p>

            <div className="mt-10">
              <button
                onClick={() => setCurrentPage('dashboard')}
                className="px-5 py-2 text-sm rounded-xl bg-yellow-400 text-black font-bold"
              >
                ← Kembali
              </button>
            </div>

          </div>
        )}

        {/* TEAM */}

        {currentPage === 'teams' && (
          <div className="max-w-5xl mx-auto bg-white/5 border border-white/10 rounded-3xl p-8 overflow-x-auto">

            <h2 className="text-3xl font-black text-yellow-400 mb-6">
              Daftar Tim
            </h2>

            <table className="w-full border-collapse">

              <thead>
                <tr className="bg-yellow-400 text-black">
                  <th className="p-4 text-left">NO</th>
                  <th className="p-4 text-left">NAMA TIM</th>
                </tr>
              </thead>

              <tbody>
                {teams.map((team, index) => (
                  <tr
                    key={team.id}
                    className="border-b border-white/10"
                  >
                    <td className="p-4">{team.id}</td>

                    <td className="p-4">
                      <input
                        value={team.name}
                        onChange={(e) =>
                          updateTeamName(index, e.target.value)
                        }
                        readOnly={!isAdmin}
                        placeholder={`Team ${team.id}`}
                        className="w-full bg-transparent outline-none"
                      />
                    </td>
                  </tr>
                ))}
              </tbody>

            </table>

            <div className="mt-10">
              <button
                onClick={() => setCurrentPage('dashboard')}
                className="px-5 py-2 text-sm rounded-xl bg-yellow-400 text-black font-bold"
              >
                ← Kembali
              </button>
            </div>

          </div>
        )}

        {/* BAGAN */}

        {currentPage === 'bracket' && (
          <div className="bg-white/5 border border-white/10 rounded-3xl p-8 overflow-x-auto">

            <h2 className="text-3xl font-black text-yellow-400 mb-8">
              Bagan Turnamen
            </h2>

            <div className="grid md:grid-cols-6 gap-6 min-w-[1200px]">

              {[
                'Penyisihan',
                '16 Besar',
                '8 Besar',
                'Semifinal',
                'Juara 3',
                'Final',
              ].map((stage) => (
                <div
                  key={stage}
                  className="bg-black/20 rounded-3xl p-4"
                >
                  <h3 className="text-center text-yellow-400 font-black mb-5">
                    {stage}
                  </h3>

                  <div className="space-y-3">
                    {Array.from({ length: 4 }).map((_, i) => (
                      <div
                        key={i}
                        className="bg-white/10 rounded-2xl p-3 text-sm"
                      >
                        Team
                      </div>
                    ))}
                  </div>
                </div>
              ))}

            </div>

            <div className="mt-10">
              <button
                onClick={() => setCurrentPage('dashboard')}
                className="px-5 py-2 text-sm rounded-xl bg-yellow-400 text-black font-bold"
              >
                ← Back
              </button>
            </div>

          </div>
        )}

        {/* ALAMAT */}

        {currentPage === 'alamat' && (
          <div className="max-w-4xl mx-auto bg-white/5 border border-white/10 rounded-3xl p-8">

            <h2 className="text-3xl font-black text-yellow-400 mb-6">
              Alamat
            </h2>

            <p className="text-lg text-gray-300 leading-8">
              Alamat: Berlokasi di lapangan bola voli Dusun Ngabar,
              Desa Ngadirejo, Kec. Kawedanan Kab. Magetan,
              Jawa Timur (Indonesia)
            </p>

            <div className="mt-8">

              <a
                href="https://maps.app.goo.gl/PqArgwMU23h4caVX7"
                target="_blank"
                rel="noreferrer"
                className="inline-block px-6 py-4 rounded-2xl bg-yellow-400 text-black font-black"
              >
                Buka Google Map
              </a>

            </div>

            <div className="mt-10">
              <button
                onClick={() => setCurrentPage('dashboard')}
                className="px-5 py-2 text-sm rounded-xl bg-yellow-400 text-black font-bold"
              >
                ← Kembali
              </button>
            </div>

          </div>
        )}

        {/* CONTACT */}

        {currentPage === 'contact' && (
          <div className="max-w-3xl mx-auto bg-white/5 border border-white/10 rounded-3xl p-8 text-center">

            <h2 className="text-3xl font-black text-yellow-400 mb-10">
              Kontak Person Turnamen
            </h2>

            <div className="space-y-6 text-lg">

              <div>
                +62 878-1161-4642
                <div className="text-gray-400 text-sm">
                  (Admin / Adifan)
                </div>
              </div>

              <div>
                +62 813-3131-4267
                <div className="text-gray-400 text-sm">
                  (Agung)
                </div>
              </div>

              <div>
                +62 812-4945-8979
                <div className="text-gray-400 text-sm">
                  (Kristian)
                </div>
              </div>

            </div>

            <div className="mt-10 flex justify-center gap-4">

              <button
                onClick={() => setCurrentPage('dashboard')}
                className="px-5 py-2 text-sm rounded-xl bg-yellow-400 text-black font-bold"
              >
                ← Dashboard
              </button>

              <button
                onClick={logoutAdmin}
                className="px-5 py-2 text-sm rounded-xl bg-red-500 text-white font-bold"
              >
                Keluar
              </button>

            </div>

          </div>
        )}

      </div>
    </div>
  );
}
