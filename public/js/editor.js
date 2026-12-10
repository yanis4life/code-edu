import { highlight } from './highlight.js';

export class CodeEditor {
  constructor(container, { language = 'javascript', value = '', minHeight = 260 } = {}) {
    this.language = language;
    this.gutter = document.createElement('div');
    this.gutter.className = 'editor-gutter';
    this.pre = document.createElement('pre');
    this.pre.className = 'editor-highlight';
    this.codeEl = document.createElement('code');
    this.pre.append(this.codeEl);
    this.textarea = document.createElement('textarea');
    this.textarea.className = 'editor-input';
    this.textarea.spellcheck = false;
    this.textarea.setAttribute('aria-label', 'Your code');
    this.textarea.setAttribute('autocapitalize', 'off');
    this.textarea.setAttribute('autocorrect', 'off');
    this.textarea.wrap = 'off';
    this.textarea.value = value;
    this.textarea.style.minHeight = `${minHeight}px`;

    const stack = document.createElement('div');
    stack.className = 'editor-stack';
    stack.append(this.pre, this.textarea);

    const body = document.createElement('div');
    body.className = 'editor-body';
    body.append(this.gutter, stack);

    this.shell = container;
    this.shell.classList.add('editor-shell');
    this.shell.innerHTML = '';
    this.shell.append(body);

    this.textarea.addEventListener('input', () => this.refresh());
    this.textarea.addEventListener('keydown', e => this.onKeydown(e));
    this.textarea.addEventListener('scroll', () => this.syncScroll());
    this.refresh();
  }

  getValue() {
    return this.textarea.value;
  }

  setValue(value) {
    this.textarea.value = value;
    this.refresh();
  }

  focus() {
    this.textarea.focus();
  }

  onKeydown(e) {
    if (e.key === 'Tab') {
      e.preventDefault();
      this.insertText('  ');
      return;
    }
    if (e.key === 'Enter') {
      const pos = this.textarea.selectionStart;
      const before = this.textarea.value.slice(0, pos);
      const currentLine = before.slice(before.lastIndexOf('\n') + 1);
      const indentMatch = currentLine.match(/^(\s*)/);
      let indent = indentMatch ? indentMatch[1] : '';
      if (/[{(:[>]\s*$/.test(currentLine.trimEnd())) indent += '  ';
      if (indent) {
        e.preventDefault();
        this.insertText('\n' + indent);
      }
    }
  }

  insertText(text) {
    const start = this.textarea.selectionStart;
    const end = this.textarea.selectionEnd;
    const value = this.textarea.value;
    this.textarea.value = value.slice(0, start) + text + value.slice(end);
    const newPos = start + text.length;
    this.textarea.selectionStart = newPos;
    this.textarea.selectionEnd = newPos;
    this.refresh();
  }

  selectNextBlank() {
    const value = this.textarea.value;
    const start = this.textarea.selectionEnd;
    const match = /_{3,}/g;
    match.lastIndex = start;
    const found = match.exec(value) || /_{3,}/.exec(value);
    this.focus();
    if (found) this.textarea.setSelectionRange(found.index, found.index + found[0].length);
  }

  syncScroll() {
    this.pre.scrollLeft = this.textarea.scrollLeft;
    this.pre.scrollTop = this.textarea.scrollTop;
    this.gutter.scrollTop = this.textarea.scrollTop;
  }

  refresh() {
    const value = this.textarea.value;
    this.codeEl.innerHTML = highlight(value, this.language) + '\n';
    const lines = value.split('\n').length;
    this.gutter.textContent = Array.from({ length: lines }, (_, i) => i + 1).join('\n');
    this.textarea.style.height = 'auto';
    const needed = Math.max(
      this.textarea.scrollHeight,
      parseInt(this.textarea.style.minHeight) || 260
    );
    this.textarea.style.height = `${needed}px`;
    this.pre.style.height = `${needed}px`;
    this.syncScroll();
  }
}
