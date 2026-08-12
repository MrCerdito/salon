// Cliente de Supabase compartido por las páginas del POS.
// Debe cargarse DESPUÉS de supabase-config.js y de la librería @supabase/supabase-js.
const SUPABASE_URL = window.SUPABASE_URL || '';
const SUPABASE_ANON_KEY = window.SUPABASE_ANON_KEY || '';

window.supabaseClient = null;
if (typeof supabase !== 'undefined' && SUPABASE_URL && SUPABASE_ANON_KEY && SUPABASE_URL.indexOf('TU-PROYECTO') === -1) {
    window.supabaseClient = supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
}
