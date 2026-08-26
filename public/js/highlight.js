const KEYWORDS = {
  javascript: ['const','let','var','function','return','if','else','for','while','of','in','switch','case','break','continue','new','class','extends','super','this','typeof','instanceof','try','catch','finally','throw','async','await','import','export','from','default','yield','static','get','set','null','undefined','true','false','do','delete'],
  java: ['public','private','protected','class','interface','extends','implements','static','final','void','int','long','double','float','boolean','char','String','new','return','if','else','for','while','do','switch','case','break','continue','try','catch','finally','throw','throws','this','super','abstract','package','import','null','true','false','enum'],
  python: ['def','return','if','elif','else','for','while','in','not','and','or','is','None','True','False','import','from','as','class','try','except','finally','raise','with','lambda','yield','global','pass','break','continue','self','print','range','len','int','str','float','bool'],
  php: ['<?php','?>','echo','print','function','return','if','elseif','else','foreach','for','while','switch','case','break','continue','new','class','public','private','protected','static','extends','implements','interface','try','catch','finally','throw','match','fn','array','true','false','null','require','include','$this'],
  kotlin: ['fun','val','var','return','if','else','when','for','while','in','is','!is','as','object','class','data','sealed','open','override','init','constructor','companion','interface','extends','null','true','false','this','super','private','public','internal','protected','suspend','it','lateinit','by','try','catch','finally','throw','vararg','out','reified'],
  sql: ['SELECT','FROM','WHERE','AND','OR','NOT','IN','BETWEEN','LIKE','IS','NULL','ORDER','BY','GROUP','HAVING','LIMIT','OFFSET','INSERT','INTO','VALUES','UPDATE','SET','DELETE','JOIN','LEFT','RIGHT','FULL','INNER','OUTER','ON','AS','DISTINCT','COUNT','SUM','AVG','MIN','MAX','CREATE','TABLE','INDEX','PRIMARY','KEY','FOREIGN','REFERENCES','EXISTS','CASE','WHEN','THEN','END','BEGIN','COMMIT','ROLLBACK','UNION','ASC','DESC','INTEGER','TEXT'],
  css: ['important'],
  xml: [],
  html: []
};

function escapeHtml(str) {
  return String(str).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

export function highlight(code, language = 'javascript') {
  const src = escapeHtml(String(code ?? ''));
  const lang = (language || '').toLowerCase();

  if (lang === 'html' || lang === 'xml') {
    return src
      .replace(/(&lt;!--[\s\S]*?--&gt;)/g, '<span class="tok-com">$1</span>')
      .replace(/(&lt;\/?)([a-zA-Z][\w:-]*)/g, '$1<span class="tok-tag">$2</span>')
      .replace(/([\w:-]+)=(&quot;.*?&quot;)/g, '<span class="tok-attr">$1</span>=<span class="tok-str">$2</span>');
  }

  if (lang === 'css') {
    return src
      .replace(/(\/\*[\s\S]*?\*\/)/g, '<span class="tok-com">$1</span>')
      .replace(/([.#]?[a-zA-Z][\w-]*)(\s*\{)/g, '<span class="tok-tag">$1</span>$2')
      .replace(/([a-z-]+)(\s*:)/g, '<span class="tok-prop">$1</span>$2')
      .replace(/(#[0-9a-fA-F]{3,8}\b|\b\d+(?:\.\d+)?(?:px|rem|em|%|vh|vw|fr|s|ms)?\b)/g, '<span class="tok-num">$1</span>');
  }

  if (lang === 'sql') {
    let out = src.replace(/(--[^\n]*)/g, '<span class="tok-com">$1</span>');
    for (const kw of KEYWORDS.sql) {
      out = out.replace(new RegExp(`\\b${kw}\\b`, 'g'), `<span class="tok-kw">${kw}</span>`);
    }
    out = out.replace(/('(?:[^']|'')*')/g, '<span class="tok-str">$1</span>');
    out = out.replace(/\b(\d+(?:\.\d+)?)\b(?![^<]*>)/g, '<span class="tok-num">$1</span>');
    return out;
  }

  let out = src;
  out = out.replace(/(&lt;!--[\s\S]*?--&gt;)/g, m => `<span class="tok-com">${m}</span>`);
  out = out.replace(/(\/\/[^\n]*)/g, '<span class="tok-com">$1</span>');
  out = out.replace(/(\/\*[\s\S]*?\*\/)/g, '<span class="tok-com">$1</span>');
  out = out.replace(/(^|\n)(\s*)(#[^\n]*)/g, '$1$2<span class="tok-com">$3</span>');

  const keywords = KEYWORDS[lang] || [];
  for (const kw of keywords) {
    const safe = kw.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    out = out.replace(new RegExp(`\\b${safe}\\b`, 'g'), `<span class="tok-kw">${kw}</span>`);
  }

  out = out.replace(/(&quot;(?:[^&]|&(?!quot;))*&quot;|'(?:[^'\\\n]|\\.)*'|`(?:[^`\\]|\\.)*`)/g, m =>
    m.includes('tok-') ? m : `<span class="tok-str">${m}</span>`
  );
  out = out.replace(/\b(\d+(?:\.\d+)?)\b(?![^<]*<\/span>)/g, '<span class="tok-num">$1</span>');
  out = out.replace(/\b([a-zA-Z_]\w*)(\s*\()/g, '<span class="tok-fn">$1</span>$2');

  return out;
}
