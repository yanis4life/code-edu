import { api } from '../api.js';
import { applyStoredTheme } from '../ui.js';

applyStoredTheme();

const form = document.getElementById('register-form');
const errBox = document.getElementById('error');
const submitBtn = form.querySelector('button[type=submit]');

form.addEventListener('submit', async e => {
  e.preventDefault();
  errBox.hidden = true;

  const username = document.getElementById('username').value.trim();
  const email = document.getElementById('email').value.trim();
  const password = document.getElementById('password').value;

  if (username.length < 3) {
    errBox.textContent = 'Username must be at least 3 characters.';
    errBox.hidden = false;
    return;
  }
  if (password.length < 8) {
    errBox.textContent = 'Password must be at least 8 characters.';
    errBox.hidden = false;
    return;
  }

  submitBtn.disabled = true;
  submitBtn.textContent = 'Creating account...';
  try {
    await api.register(username, email, password);
    location.href = '/dashboard';
  } catch (err) {
    errBox.textContent = err.message;
    errBox.hidden = false;
    submitBtn.disabled = false;
    submitBtn.textContent = 'Create my account';
  }
});
