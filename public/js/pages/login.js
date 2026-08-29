import { api } from '../api.js';
import { applyStoredTheme } from '../ui.js';

applyStoredTheme();

var form = document.getElementById('login-form');
var errBox = document.getElementById('error');
var submitBtn = form.querySelector('button[type=submit]');

form.addEventListener('submit', async function(e) {
  e.preventDefault();
  errBox.hidden = true;
  submitBtn.disabled = true;
  submitBtn.textContent = 'Signing in...';
  try {
    await api.login(
      document.getElementById('login').value.trim(),
      document.getElementById('password').value
    );
    location.href = '/dashboard';
  } catch (err) {
    errBox.textContent = err.message;
    errBox.hidden = false;
    submitBtn.disabled = false;
    submitBtn.textContent = 'Sign in';
  }
});