const name = document.getElementById('demo-name');
const output = document.getElementById('demo-output');
const status = document.getElementById('demo-status');
document.getElementById('demo-run').addEventListener('click', () => {
  output.textContent = `Hello, ${name.value || 'coder'}`;
  status.textContent = 'Finished';
});
name.addEventListener('input', () => {
  name.style.width = Math.min(18, Math.max(3, name.value.length + 1)) + 'ch';
  status.textContent = 'Ready to run';
});
