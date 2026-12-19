// Unit checks for the embedded guide scripts, without starting a browser.
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const source = fs.readFileSync(path.join(__dirname, '../docs/guide-utilisation/src/gabarit.html'), 'utf8');
const scripts = [...source.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(match => match[1]);

function node(text = '') {
  const handlers = {};
  const classes = new Set();
  const attributes = {};
  return {
    value: '', textContent: text, hidden: false, dataset: {},
    classList: {
      toggle(name, on) { on ? classes.add(name) : classes.delete(name); },
      contains(name) { return classes.has(name); },
    },
    addEventListener(name, callback) { handlers[name] = callback; },
    emit(name, event = {}) { handlers[name](event); },
    setAttribute(name, value) { attributes[name] = value; },
    getAttribute(name) { return attributes[name]; }, querySelector() { return { textContent: '' }; },
    removeAttribute(name) { delete attributes[name]; delete this[name]; },
    showModal() { this.open = true; },
    close() { this.open = false; this.emit('close'); },
    focus() { this.focused = true; },
  };
}

function fixture(appTheme, savedTheme, storageBlocked) {
  const elements = Object.fromEntries(['docTheme', 'docThemeState', 'docSearch', 'clearSearch', 'searchCount', 'railToggle', 'railNav', 'captureZoom', 'captureZoomImage', 'zoom-size', 'zoom-close'].map(id => [id, node()]));
  const captures = ['clair', 'sombre'].map(theme => {
    const button = node();
    const image = { src: `captures/documentation/exemple-${theme}.png`, alt: `Exemple ${theme}` };
    button.querySelector = () => image;
    return button;
  });
  const sections = [node('Cotisations : échéance et règlements'), node('Administration des comptes'), node('Documents et assemblées')];
  sections.forEach((section, index) => section.id = `chapter${index}`);
  const items = Object.fromEntries(sections.map(section => [section.id, node()]));
  const saved = new Map(savedTheme ? [['resido-doc-theme', savedTheme]] : []);
  const document = {
    documentElement: node(), body: node(),
    getElementById(id) { return elements[id]; },
    querySelectorAll(selector) { return selector === '.chapter' ? sections : selector === '.capture-link' ? captures : []; },
    querySelector(selector) { return items[/data-chapter="([^"]+)"/.exec(selector)?.[1]]; },
  };
  const window = { addEventListener() {}, dispatchEvent() {} };
  const context = vm.createContext({ document, window, location: { search: appTheme ? `?appTheme=${appTheme}` : '', hash: '' },
    URLSearchParams, matchMedia: () => ({ matches: false }), Event: class {},
    localStorage: {
      getItem(key) { if (storageBlocked) throw Error('denied'); return saved.get(key) || null; },
      setItem(key, value) { if (storageBlocked) throw Error('denied'); saved.set(key, value); },
    },
  });
  scripts.forEach(script => vm.runInContext(script, context));
  return { elements, sections, items, document, saved, captures };
}

let state = fixture('dark', null, false);
assert.equal(state.document.documentElement.dataset.theme, 'dark');
assert.equal(state.elements.docTheme.getAttribute('aria-checked'), 'true');
state.elements.docTheme.emit('click');
assert.equal(state.document.documentElement.dataset.theme, 'light');
assert.equal(state.saved.get('resido-doc-theme'), 'light');
assert.equal(state.elements.docTheme.getAttribute('aria-checked'), 'false');
assert.equal(state.elements.docThemeState.textContent, 'Documentation et captures claires');
state.elements.docTheme.emit('click');
assert.equal(state.document.documentElement.dataset.theme, 'dark');
assert.equal(state.elements.docThemeState.textContent, 'Documentation et captures sombres');
state.elements.docSearch.value = 'COTISATIONS echeance'; state.elements.docSearch.emit('input');
assert.deepEqual(state.sections.map(section => section.hidden), [false, true, true]);
assert.equal(state.items.chapter1.hidden, true);
state.elements.docSearch.value = 'introuvable'; state.elements.docSearch.emit('input');
assert.match(state.elements.searchCount.textContent, /^0 /);
state.elements.clearSearch.emit('click');
assert.ok(state.sections.every(section => !section.hidden));
assert.equal(state.elements.docSearch.focused, true);
state = fixture('light', 'dark', false);
assert.equal(state.document.documentElement.dataset.theme, 'dark', 'Un choix explicite prime le theme transmis');
state = fixture('light', null, true);
state.elements.docTheme.emit('click');
assert.equal(state.document.documentElement.dataset.theme, 'dark', 'Le theme fonctionne meme sans localStorage');
assert.equal(fixture(null, null, false).document.documentElement.dataset.theme, 'light');
state = fixture('light', null, false);
state.captures[0].emit('click');
assert.equal(state.elements.captureZoom.open, true);
assert.equal(state.elements.captureZoomImage.src, 'captures/documentation/exemple-clair.png');
assert.equal(state.elements.captureZoomImage.alt, 'Exemple clair');
assert.equal(state.document.body.classList.contains('capture-zoom-open'), true);
state.elements['zoom-size'].emit('click');
assert.equal(state.elements.captureZoom.classList.contains('actual'), true);
assert.equal(state.elements['zoom-size'].getAttribute('aria-pressed'), 'true');
state.elements['zoom-size'].emit('click');
assert.equal(state.elements.captureZoom.classList.contains('actual'), false);
state.elements.captureZoom.emit('click', { target: state.elements.captureZoomImage });
assert.equal(state.elements.captureZoom.open, true, 'Un clic sur l image conserve la visionneuse');
state.elements['zoom-close'].emit('click');
assert.equal(state.elements.captureZoom.open, false);
assert.equal(state.document.body.classList.contains('capture-zoom-open'), false);
assert.equal(state.captures[0].focused, true);
state.captures[1].emit('click');
assert.equal(state.elements.captureZoomImage.src, 'captures/documentation/exemple-sombre.png');
let cancelled = false;
state.elements.captureZoom.emit('cancel', { preventDefault() { cancelled = true; } });
assert.equal(cancelled, true);
assert.equal(state.elements.captureZoom.open, false, 'Echap ferme la visionneuse');
state.captures[0].emit('click');
assert.equal(state.elements['zoom-size'].getAttribute('aria-pressed'), 'false');
state.elements.captureZoom.emit('click', { target: state.elements.captureZoom });
assert.equal(state.elements.captureZoom.open, false, 'Le fond ferme la visionneuse');
console.log('OK: theme, recherche, agrandissement dans la page, taille reelle, fermeture bouton/Echap/fond et retour du focus.');
