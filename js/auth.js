// Auth page logic (login.html)

document.addEventListener('DOMContentLoaded', () => {
  const signinTab = document.getElementById('tab-signin');
  const signupTab = document.getElementById('tab-signup');
  const signinForm = document.getElementById('signin-form');
  const signupForm = document.getElementById('signup-form');
  const errorBanner = document.getElementById('error-banner');
  const successBanner = document.getElementById('success-banner');

  // If already logged in, redirect to index
  _supabase.auth.getSession().then(({ data: { session } }) => {
    if (session) window.location.href = 'index.html';
  });

  // Tab switching
  signinTab.addEventListener('click', () => {
    signinTab.classList.add('active');
    signupTab.classList.remove('active');
    signinForm.hidden = false;
    signupForm.hidden = true;
    hideMessages();
  });

  signupTab.addEventListener('click', () => {
    signupTab.classList.add('active');
    signinTab.classList.remove('active');
    signupForm.hidden = false;
    signinForm.hidden = true;
    hideMessages();
  });

  // Sign In
  signinForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    hideMessages();
    const email = signinForm.querySelector('[name="email"]').value.trim();
    const password = signinForm.querySelector('[name="password"]').value;

    if (!email || !password) return showError('Please fill in all fields.');

    const submitBtn = signinForm.querySelector('button[type="submit"]');
    submitBtn.disabled = true;
    submitBtn.innerHTML = '<span class="spinner"></span> Signing in...';

    const { error } = await _supabase.auth.signInWithPassword({ email, password });

    if (error) {
      showError(error.message);
      submitBtn.disabled = false;
      submitBtn.textContent = 'Sign In';
    } else {
      window.location.href = 'index.html';
    }
  });

  // Sign Up
  signupForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    hideMessages();
    const email = signupForm.querySelector('[name="email"]').value.trim();
    const password = signupForm.querySelector('[name="password"]').value;
    const confirm = signupForm.querySelector('[name="confirm"]').value;

    if (!email || !password || !confirm) return showError('Please fill in all fields.');
    if (password.length < 8) return showError('Password must be at least 8 characters.');
    if (password !== confirm) return showError('Passwords do not match.');

    const submitBtn = signupForm.querySelector('button[type="submit"]');
    submitBtn.disabled = true;
    submitBtn.innerHTML = '<span class="spinner"></span> Creating account...';

    const { error } = await _supabase.auth.signUp({ email, password });

    if (error) {
      showError(error.message);
      submitBtn.disabled = false;
      submitBtn.textContent = 'Create Account';
    } else {
      showSuccess('Account created! Check your email for a confirmation link.');
      submitBtn.disabled = false;
      submitBtn.textContent = 'Create Account';
    }
  });

  function showError(msg) {
    errorBanner.textContent = msg;
    errorBanner.hidden = false;
    errorBanner.focus();
  }

  function showSuccess(msg) {
    successBanner.textContent = msg;
    successBanner.hidden = false;
  }

  function hideMessages() {
    errorBanner.hidden = true;
    successBanner.hidden = true;
  }
});
