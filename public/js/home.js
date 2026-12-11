const name = document.getElementById('demo-name');
const output = document.getElementById('demo-output');
const status = document.getElementById('demo-status');

function runDemo() {
  output.textContent = `Hello, ${name.value || 'coder'}`;
  status.lastChild.textContent = ' Finished';
  status.classList.add('is-finished');
  output.classList.remove('is-updated');
  requestAnimationFrame(() => output.classList.add('is-updated'));
}

document.getElementById('demo-run').addEventListener('click', runDemo);
name.addEventListener('input', () => {
  name.style.width = Math.min(18, Math.max(3, name.value.length + 1)) + 'ch';
  status.lastChild.textContent = ' Ready to run';
  status.classList.remove('is-finished');
});
name.addEventListener('keydown', event => {
  if (event.key === 'Enter') {
    event.preventDefault();
    runDemo();
  }
});

const practiceWindow = document.querySelector('.practice-window');
practiceWindow.addEventListener('pointermove', event => {
  if (event.pointerType === 'touch') return;
  const bounds = practiceWindow.getBoundingClientRect();
  practiceWindow.style.setProperty('--pointer-x', `${event.clientX - bounds.left}px`);
  practiceWindow.style.setProperty('--pointer-y', `${event.clientY - bounds.top}px`);
});
practiceWindow.addEventListener('pointerleave', () => {
  practiceWindow.style.setProperty('--pointer-x', '96%');
  practiceWindow.style.setProperty('--pointer-y', '2%');
});

if ('IntersectionObserver' in window && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
  document.documentElement.classList.add('motion-ready');
  const observer = new IntersectionObserver(entries => {
    entries.forEach(entry => {
      if (!entry.isIntersecting) return;
      entry.target.classList.add('visible');
      observer.unobserve(entry.target);
    });
  }, { threshold: 0.12, rootMargin: '0px 0px -35px 0px' });
  document.querySelectorAll('.reveal').forEach(element => observer.observe(element));
}
