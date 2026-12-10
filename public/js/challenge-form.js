import { el } from './ui.js';

export function challengeForm(challenge, submit) {
  const form = el('form', { class: 'challenge-form' });
  form.append(el('p', { text: challenge.prompt }));
  if (challenge.code) form.append(el('pre', { class: 'code-sample', text: challenge.code }));
  let field;
  if (challenge.type === 'mcq') {
    field = el('select', { 'aria-label': 'Your answer', required: true },
      el('option', { value: '', text: 'Choose an answer', disabled: true, selected: true }),
      (challenge.options || []).map((option, index) => el('option', { value: String(index), text: option })));
  } else if (['complete', 'fix'].includes(challenge.type)) {
    field = el('textarea', { rows: 12, 'aria-label': 'Your code', spellcheck: false });
    field.value = challenge.starter || '';
  } else {
    field = el('textarea', { rows: 3, 'aria-label': 'Your answer', required: true });
    if (challenge.type === 'order') {
      form.append(el('ol', {}, (challenge.items || []).map((item, index) => el('li', { text: index + ': ' + item }))));
      form.append(el('p', { class: 'muted small', text: 'Enter the item numbers in order, separated by commas. Numbers start at 0.' }));
    }
  }
  const button = el('button', { class: 'btn btn-primary', type: 'submit', text: 'Submit answer' });
  const feedback = el('p', { role: 'status', class: 'small', 'aria-live': 'polite' });
  form.append(el('div', { class: 'field' }, field), button, feedback);
  form.addEventListener('submit', async event => {
    event.preventDefault();
    button.disabled = true;
    try {
      await submit({ answer: field.value, code: field.value }, feedback);
    } catch (error) {
      feedback.textContent = error.message;
    } finally {
      button.disabled = false;
    }
  });
  return form;
}
