// Supabase client initialisation
const _supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

async function requireAuth() {
  const { data: { session } } = await _supabase.auth.getSession();
  if (!session) {
    window.location.href = 'login.html';
    return null;
  }
  return session;
}

async function getCurrentUser() {
  const { data: { user } } = await _supabase.auth.getUser();
  return user;
}

// Check if current user is admin
async function checkIsAdmin() {
  const user = await getCurrentUser();
  if (!user) return false;
  const { data: profile } = await _supabase
    .from('profiles')
    .select('role')
    .eq('id', user.id)
    .single();
  return profile && profile.role === 'admin';
}

// Listen for auth changes — only redirect if NOT on login page
_supabase.auth.onAuthStateChange((event) => {
  const isLoginPage = window.location.pathname.endsWith('login.html') ||
                      window.location.pathname === '/' && !document.getElementById('task-grid');
  if (event === 'SIGNED_OUT' && !isLoginPage) {
    window.location.href = 'login.html';
  }
});
