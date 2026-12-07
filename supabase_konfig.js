/**
 * Konfigurasi Koneksi Supabase & Gemini AI untuk RPL-BK PRO
 * File pendukung untuk repositori GitHub Pages / Web Statis
 */

const RPL_BK_CONFIG = {
  supabaseUrl: "https://wovgnnhapdukcxffyddk.supabase.co",
  supabasePublishableKey: "sb_publishable_ZPHAzPx_Oa6muhtEHBw5rQ_gXCEajU0",
  geminiApiKey: "AQ.Ab8RN6KgEBm-PSM8apnoDdX6-zZGfh20D1jhothtP5jRP4M4-Q"
};

/**
 * Inisialisasi klien Supabase (membutuhkan @supabase/supabase-js v2 pada HTML)
 * @returns {object|null} Instance Supabase Client atau null jika gagal
 */
function createRplSupabaseClient() {
  if (typeof window === "undefined" || !window.supabase) {
    console.warn("Library @supabase/supabase-js belum dimuat.");
    return null;
  }

  const url = (localStorage.getItem("rpl_bk_sb_url") || RPL_BK_CONFIG.supabaseUrl).trim();
  const key = (localStorage.getItem("rpl_bk_sb_publishable_key") || RPL_BK_CONFIG.supabasePublishableKey).trim();

  try {
    return window.supabase.createClient(url, key);
  } catch (error) {
    console.error("Gagal membuat koneksi Supabase:", error);
    return null;
  }
}

/**
 * Mengambil data workspace (Data Sekolah & Arsip RPL) milik user tertentu
 * @param {object} client - Instance Supabase Client
 * @param {string} userId - UUID user dari tabel rpl_users
 */
async function fetchUserWorkspace(client, userId) {
  if (!client || !userId) return null;
  const { data, error } = await client
    .from("rpl_user_workspace")
    .select("school_data, rpl_list, updated_at")
    .eq("user_id", userId)
    .maybeSingle();

  if (error) {
    console.error("Gagal mengambil workspace user:", error.message);
    return null;
  }
  return data;
}

/**
 * Menyimpan / menyinkronkan data sekolah & daftar RPL user ke Supabase
 * @param {object} client - Instance Supabase Client
 * @param {string} userId - UUID user dari tabel rpl_users
 * @param {object} schoolData - Objek identitas sekolah & tanda tangan
 * @param {Array} rplList - Array kumpulan RPL tersimpan milik user
 */
async function saveUserWorkspace(client, userId, schoolData, rplList) {
  if (!client || !userId) return { error: new Error("Client atau User ID tidak valid") };
  return await client.from("rpl_user_workspace").upsert(
    {
      user_id: userId,
      school_data: schoolData || {},
      rpl_list: Array.isArray(rplList) ? rplList : [],
      updated_at: new Date().toISOString()
    },
    { onConflict: "user_id" }
  );
}
