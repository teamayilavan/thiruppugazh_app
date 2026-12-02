/* Thiruppugazh redesign v2: interactive mockups (vanilla JS, no build step).
   Same five tabs as the live app. Icons: Material Symbols (native to Flutter, no new dependency). */
const D = window.DATA;
const ms = (n, f = false, c = '') => `<span class="ms ${f ? 'f' : ''} ${c}" aria-hidden="true">${n}</span>`;

const G = { lang: 'ta', lyr: 'ta', theme: 'light', size: 1, view: 'gallery', cmp: true };
const SIZES = [16, 18, 20, 22, 24], CSIZES = [26, 29, 32, 35, 38];
const tt = (ta, en) => (G.lang === 'ta' ? ta : en);
const nameOf = s => (G.lang === 'en' && s.en ? s.en : s.title);
const placeOf = s => (G.lang === 'en' && s.enPlace ? s.enPlace : s.place);
const fmt = n => n.toLocaleString('en-IN');
const dots = s => s.replace(/\s*\.{3,}\s*/g, ' <span class="dots">…</span> ');
const verses = (lines, n) => { const v = []; for (let i = 0; i < lines.length; i += n) v.push(lines.slice(i, i + n)); return v; };
const ABODES = [
  ['திருப்பரங்குன்றம்', 'Thiruparankundram', 14], ['திருச்செந்தூர்', 'Thiruchendur', 84], ['பழநி', 'Pazhani', 98],
  ['சுவாமிமலை', 'Swamimalai', 40], ['திருத்தணிகை', 'Thiruthani', 64], ['பழமுதிர்ச்சோலை', 'Pazhamudircholai', 16],
];
function lyricData() {
  const d = D.detail, tr = G.lyr === 'tr' && d.enLines.length;
  return { lines: tr ? d.enLines : d.lines, tune: tr ? d.enTune : d.tune, words: tr ? d.enWords : d.words, means: tr ? d.enMeanings : d.meanings, hl: tr ? 'kuviththAy' : 'குவித்தாய்', tr };
}

class Phone {
  constructor(el, o = {}) {
    this.el = el;
    Object.assign(this, { route: 'songs', stack: [], seg: 'padal', lib: 'hl', overlay: null, fav: new Set([1, 6, 170, 642]), awake: true, remind: true,
      ci: 2, auto: false, playing: false, pace: 10, showTune: true, query: 'muthaitharu', theme: 'light', toast: null, scrollTo: null }, o);
    this.initScroll = o.scrollTo || null;
    el.addEventListener('click', e => { const a = e.target.closest('[data-a]'); if (a && !(/ov/.test(a.className) && e.target !== a)) { e.preventDefault(); this.act(a.dataset.a, a.dataset); } });
    el.addEventListener('input', e => { if (e.target.matches('[data-input]')) { this[e.target.dataset.input] = e.target.value; this.render(true); } });
    this.render();
  }
  go(r) { this.stack.push(this.route); this.route = r; this.overlay = null; this.render(); }
  tab(r) { this.stack = []; this.route = r; this.overlay = null; this.render(); }
  back() { this.route = this.stack.pop() || 'songs'; this.overlay = null; this.render(); }
  act(a, d) {
    const A = {
      go: () => this.go(d.r), tab: () => this.tab(d.r), back: () => this.back(),
      seg: () => { this.seg = d.v; this.render(); }, lib: () => { this.lib = d.v; this.render(); },
      fav: () => { this.fav.has(642) ? this.fav.delete(642) : this.fav.add(642); this.render(); },
      sheet: () => { this.overlay = 'sheet'; this.render(); }, dlg: () => { this.overlay = 'dlg:' + d.v; this.render(); },
      close: () => { this.overlay = null; this.render(); }, tog: () => { this[d.v] = !this[d.v]; this.render(); },
      lyr: () => { G.lyr = d.v; App.refresh(); }, lang: () => { G.lang = d.v; App.refresh(); }, theme: () => { G.theme = d.v; App.refresh(); },
      chant: () => { this.ci = 0; this.finished = false; this.go('chant'); },
      cnext: () => { if (this.ci < 7) this.ci++; else { this.finished = true; this.playing = false; } this.render(); },
      cprev: () => { if (this.ci > 0) this.ci--; this.finished = false; this.render(); },
      cmode: () => { this.auto = d.v === 'auto'; this.playing = this.auto; this.render(); },
      cplay: () => { this.playing = !this.playing; this.render(); },
      cpace: () => { const P = [5, 10, 15, 20, 30, 60]; this.pace = P[(P.indexOf(this.pace) + 1) % P.length]; this.render(); },
      ctune: () => { this.showTune = !this.showTune; this.render(); },
      size: () => { G.size = Math.max(0, Math.min(4, G.size + (+d.v))); App.refresh(); },
      again: () => { this.ci = 0; this.finished = false; this.render(); },
      toast: () => { this.toast = d.v; this.render(); setTimeout(() => { this.toast = null; this.render(); }, 1700); },
    };
    (A[a] || (() => {}))();
  }
  applySize() { this.el.style.setProperty('--lyric', SIZES[G.size] + 'px'); this.el.style.setProperty('--chant', CSIZES[G.size] + 'px'); }
  render(keepFocus) {
    clearInterval(this.timer);
    const old = this.el.querySelector('.body'), top = old ? old.scrollTop : 0, same = this.lastKey === this.route + this.seg + this.lib;
    this.el.className = 'phone' + (this.real ? ' real' : ''); this.el.dataset.theme = this.theme;
    this.el.style.setProperty('--lyric', SIZES[G.size] + 'px'); this.el.style.setProperty('--chant', CSIZES[G.size] + 'px'); this.el.style.setProperty('--pace', this.pace + 's');
    const s = { songs: () => this.songs(), temples: () => this.temples(), categories: () => this.categories(), library: () => this.library(), more: () => this.more(), song: () => this.song(), chant: () => this.chant(), search: () => this.search() }[this.route]();
    this.el.innerHTML = `<div class="cam"></div><div class="status"><span>9:41</span><span class="sb-r"><svg viewBox="0 0 24 24"><path d="M2 9c5.500-5 14.500-5 20 0l-2 2c-4.500-4-11.500-4-16 0zM6 13c3.500-3 8.500-3 12 0l-2 2c-2.500-2-5.500-2-8 0zM10 17c1.200-1 2.800-1 4 0l-2 2z"/></svg><svg viewBox="0 0 24 24"><path d="M2 20h20L22 4z"/></svg><svg viewBox="0 0 24 24"><rect x="6" y="2" width="12" height="20" rx="2.500"/></svg></span></div>${s}${this.overlayHtml()}${this.toast ? `<div class="toast">${this.toast}</div>` : ''}<div class="gesture"></div>`;
    const body = this.el.querySelector('.body');
    if (body) {
      if (this.scrollTo) { body.scrollTop = this.scrollTo; this.scrollTo = null; } else if (same) body.scrollTop = top;
      const sent = this.el.querySelector('#sent');
      if (sent) new IntersectionObserver(([e]) => this.el.classList.toggle('scrolled', !e.isIntersecting), { root: body }).observe(sent);
    }
    this.el.querySelectorAll('.chips').forEach(m => { const on = m.querySelector('.on'); if (on) m.scrollLeft = Math.max(0, on.offsetLeft + on.offsetWidth - m.clientWidth + 20); });
    this.lastKey = this.route + this.seg + this.lib;
    if (keepFocus) { const i = this.el.querySelector('[data-input]'); if (i) { i.focus(); i.setSelectionRange(i.value.length, i.value.length); } }
    if (this.route === 'chant' && this.auto && this.playing && !this.finished)
      this.timer = setInterval(() => { if (this.ci < 7) this.ci++; else { this.finished = true; this.playing = false; } this.render(); }, this.pace * 1000);
  }

  tabbar() {
    const T = [['songs', 'music_note', tt('பாடல்கள்', 'Songs')], ['temples', 'temple_hindu', tt('கோயில்கள்', 'Temples')], ['categories', 'category', tt('வகைகள்', 'Categories')],
      ['library', 'collections_bookmark', tt('தொகுப்பு', 'Library')], ['more', 'more_horiz', tt('மேலும்', 'More')]];
    return `<nav class="tabbar">${T.map(([r, ic, l]) => `<button class="tab ${this.route === r ? 'on' : ''}" data-a="tab" data-r="${r}"><span class="pill">${ms(ic, this.route === r)}</span>${l}</button>`).join('')}</nav>`;
  }

  /* ── Songs (home) ─────────────────────────────────────────── */
  songs() {
    const t = D.songs.find(x => x.id === 642);
    return `<div class="screen">
      <div class="appbar float"><span class="ab-title">${tt('திருப்புகழ்', 'Thiruppugazh')}</span><button class="ib" data-a="go" data-r="search" aria-label="${tt('தேடு', 'Search')}">${ms('search')}</button></div>
      <div class="body">
        <h1 class="page-title">${tt('திருப்புகழ்', 'Thiruppugazh')}</h1>
        <div class="banner"><img src="assets/hero.webp" alt=""></div>
        <button class="field" data-a="go" data-r="search">${ms('search')}<span>${tt('பாடல், கோயில், வரிகளைத் தேடு', 'Search songs, temples, lyrics')}</span></button>
        <div id="sent" style="height:14px"></div>
        <button class="tile" data-a="go" data-r="song"><span class="lead">${ms('today')}</span><span><div class="k">${tt('இன்றைய பாடல்', "Today's song")}</div><div class="t">${nameOf(t)}</div><div class="s">${placeOf(t)}</div></span><span class="end">${ms('chevron_right')}</span></button>
        <button class="tile" data-a="go" data-r="song"><span class="lead">${ms('play_circle')}</span><span style="flex:1"><div class="k">${tt('விட்ட இடத்திலிருந்து தொடரவும்', 'Continue where you left off')}</div><div class="t">${nameOf(t)}</div><div class="s">${tt('பாராயணம்: 8 இல் 3', 'Chanting: 3 of 8')}</div><div class="bar"><i style="width:37.5%"></i></div></span><span class="end">${ms('chevron_right')}</span></button>
        <div class="actions"><button class="btn outline" data-a="tab" data-r="categories">${ms('favorite', true, 'sm')}${tt('பிடித்தவை', 'Favorites')}</button><button class="btn outline" data-a="go" data-r="song">${ms('shuffle', false, 'sm')}${tt('சீரற்ற பாடல்', 'Random song')}</button></div>
        <div class="sec-label">${tt('அனைத்து பாடல்கள்', 'All songs')} (${fmt(D.total)})</div>
        <ul class="group">${D.songs.map(s => `<li><button class="row" data-a="go" data-r="song"><span class="num">${s.id}</span><span><div class="t">${nameOf(s)}</div><div class="s">${placeOf(s)}</div></span>${this.fav.has(s.id) ? `<span class="end">${ms('favorite', true, 'sm')}</span>` : ''}</button></li>`).join('')}</ul>
      </div>${this.tabbar()}</div>`;
  }

  /* ── Song page ────────────────────────────────────────────── */
  song() {
    const d = D.detail, L = lyricData(), V = verses(L.lines, L.tune.length || 2), fav = this.fav.has(642);
    let c = '';
    if (this.seg === 'padal') {
      c = `<div class="tool"><div class="seg2"><button class="${G.lyr === 'ta' ? 'on' : ''}" data-a="lyr" data-v="ta">தமிழ்</button><button class="${G.lyr === 'tr' ? 'on' : ''}" data-a="lyr" data-v="tr">English</button></div>
        <div class="sz"><button data-a="size" data-v="-1" aria-label="${tt('சிறிதாக்கு', 'Smaller text')}">A−</button><button data-a="size" data-v="1" aria-label="${tt('பெரிதாக்கு', 'Larger text')}">A+</button></div></div>` +
        V.map((v, i) => {
          let h = v.map(l => `<div>${dots(l)}</div>`).join('');
          if (i === 2) h = h.replace(L.hl, `<mark>${L.hl}</mark>`);
          return `<div class="verse"><div class="vno">${i + 1}</div><div style="flex:1"><div class="vlines">${h}</div></div></div>`;
        }).join('') +
        `<div class="more"><h4>${tt('என் குறிப்பு', 'My note')}</h4><div class="notecard">${tt('கந்த சஷ்டி ஆறு நாளும் இந்தப் பாடலைப் பாராயணம் செய்ய வேண்டும்.', 'Chant this song on all six days of Skanda Sashti.')}<div class="src">${ms('edit', false, 'sm')}${tt('தொட்டுத் திருத்து', 'Tap to edit')}</div></div></div>
        <div class="more"><h4>${tt('மேலும் அறிய', 'Learn more')}</h4><div class="wrap">
          <button class="chip" data-a="dlg" data-v="youtube.com">${ms('open_in_new', false, 'sm')}YouTube</button><button class="chip" data-a="dlg" data-v="kaumaram.com">${ms('open_in_new', false, 'sm')}${tt('கௌமாரம்', 'Kaumaram')}</button>
          <button class="chip" data-a="dlg" data-v="mayuragiri.com">${ms('open_in_new', false, 'sm')}${tt('மயூரகிரி', 'Mayuragiri')}</button><button class="chip" data-a="dlg" data-v="google.com">${ms('open_in_new', false, 'sm')}Google</button>
          <button class="chip" data-a="toast" data-v="${tt('இணைப்பைச் சேர்', 'Add a link')}">${ms('add_link', false, 'sm')}${tt('இணைப்பைச் சேர்', 'Add link')}</button></div></div>`;
    } else if (this.seg === 'padham') {
      const P = L.tr ? L.lines : d.padham;
      c = `<div class="hint">${L.tr ? tt('இந்தப் பாடலுக்கு ஆங்கிலப் பதம் பிரிப்பு இல்லை. எழுத்துப்பெயர்ப்பு காட்டப்படுகிறது.', 'No English word split for this song. Showing the transliteration.') : tt('சொற்களைப் பிரித்துப் படிக்க எளிதாக.', 'Words separated so each line is easier to read.')}</div>` +
        verses(P, 2).map((v, i) => `<div class="verse"><div class="vno">${i + 1}</div><div class="vlines">${v.map(l => `<div>${l.replace(/\s[–—]\s?/g, ' - ')}</div>`).join('')}</div></div>`).join('');
    } else {
      c = L.words.map((w, i) => `<div class="pair"><div class="w">${w.replace(/:$/, '')}</div><div class="m">${(L.means[i] || '').replace(/^\.\.\.\s*/, '')}</div></div>`).join('');
    }
    return `<div class="screen">
      <div class="appbar"><button class="ib" data-a="back" aria-label="${tt('பின்', 'Back')}">${ms('arrow_back')}</button><span class="sp"></span>
        <button class="ib" data-a="fav" aria-label="${tt('பிடித்தவை', 'Favorite')}" style="color:${fav ? 'var(--primary)' : 'var(--ink)'}">${ms('favorite', fav)}</button>
        <button class="ib" data-a="sheet" aria-label="${tt('வகையில் சேர்', 'Add to category')}">${ms('playlist_add')}</button>
        <button class="ib" data-a="toast" data-v="${tt('பகிர்', 'Share')}" aria-label="${tt('பகிர்', 'Share')}">${ms('share')}</button></div>
      <div class="body">
        <h1 class="song-title">${nameOf(d)}</h1>
        <button class="temple-row" data-a="tab" data-r="temples">${ms('temple_hindu', false, 'sm')}<small>${tt('திருத்தலம்', 'Temple')}</small><b>${placeOf(d)}</b>${ms('chevron_right')}</button>
        <div class="tune"><div class="k">${ms('music_note', false, 'sm')}${tt('சந்தம்', 'Tune')}</div><p>${L.tune.map(dots).join('<br>')}</p></div>
        <div class="tabs">${[['padal', tt('பாடல்', 'Lyrics')], ['padham', tt('பதம் பிரித்தது', 'Word split')], ['porul', tt('பொருள்', 'Meaning')]].map(([k, l]) => `<button class="${this.seg === k ? 'on' : ''}" data-a="seg" data-v="${k}">${l}</button>`).join('')}</div>
        ${c}</div>
      <div class="bottombar"><button class="btn primary block" data-a="chant">${ms('play_arrow', true)}${tt('பாராயணம் தொடங்கு', 'Start chanting')}</button></div></div>`;
  }

  /* ── Chanting ─────────────────────────────────────────────── */
  chant() {
    const L = lyricData(), V = verses(L.lines, L.tune.length || 2), i = Math.min(this.ci, V.length - 1), C = 2 * Math.PI * 41;
    const body = this.finished
      ? `<div class="cbody"><div class="lead" style="width:72px;height:72px;border-radius:50%">${ms('check', false, '')}</div><div style="font-size:28px;font-weight:700;margin-top:18px">${tt('பாடல் நிறைவு', 'Song complete')}</div><div style="color:var(--ink-3);margin-top:6px;font-size:17px">${nameOf(D.detail)}</div>
        <div style="display:flex;gap:10px;margin-top:26px"><button class="btn tonal" data-a="again">${tt('மீண்டும் தொடங்கு', 'Start again')}</button><button class="btn outline" data-a="back">${tt('முடி', 'Done')}</button></div></div>`
      : `<div class="cbody">${this.showTune ? `<div class="cue"><b>${tt('சந்தம்', 'Tune')}</b>${L.tune.map(dots).join('<br>')}</div>` : ''}<div class="cverse">${V[i].map(l => `<div>${dots(l)}</div>`).join('')}</div></div>`;
    return `<div class="screen">
      <div class="chant-top"><button class="ib" data-a="back" aria-label="${tt('மூடு', 'Close')}">${ms('close')}</button><div class="mid">${nameOf(D.detail)}</div>
        <button class="ib" data-a="ctune" aria-label="${tt('சந்தம் காட்டு', 'Show tune')}" style="color:${this.showTune ? 'var(--primary)' : 'var(--ink-3)'}">${ms('music_note', this.showTune)}</button>
        <button class="ib" data-a="size" data-v="1" aria-label="${tt('பெரிதாக்கு', 'Larger text')}" style="font-weight:700;font-size:17px">A+</button></div>
      <div class="prog"><div class="track"><i style="width:${this.finished ? 100 : ((i + 1) / V.length) * 100}%"></i></div><span>${this.finished ? '' : tt(V.length + ' இல் ' + (i + 1), (i + 1) + ' of ' + V.length)}</span></div>${body}
      ${this.finished ? '' : `<div class="cctl"><div class="cmode"><div class="seg2"><button class="${this.auto ? '' : 'on'}" data-a="cmode" data-v="manual">${tt('கைமுறை', 'Manual')}</button><button class="${this.auto ? 'on' : ''}" data-a="cmode" data-v="auto">${tt('தானியங்கி', 'Auto')}</button></div>
        ${this.auto ? `<button class="chip" data-a="cpace">${ms('timer', false, 'sm')}${this.pace === 60 ? tt('1 நிமி', '1 min') : tt(this.pace + ' வி', this.pace + ' s')}</button>` : ''}</div>
        ${this.auto ? `<div class="cnav auto"><button class="circ ${i === 0 ? 'dis' : ''}" data-a="cprev" aria-label="${tt('முந்தையது', 'Previous')}">${ms('chevron_left')}</button>
          <button class="pbtn" data-a="cplay" aria-label="${this.playing ? tt('நிறுத்து', 'Pause') : tt('இயக்கு', 'Play')}">${this.playing ? `<svg viewBox="0 0 90 90" style="--c:${C}"><circle class="t0" cx="45" cy="45" r="41"/><circle class="t1" cx="45" cy="45" r="41" stroke-dasharray="${C}"/></svg>` : ''}${ms(this.playing ? 'pause' : 'play_arrow', true)}</button>
          <button class="circ" data-a="cnext" aria-label="${tt('அடுத்தது', 'Next')}">${ms('chevron_right')}</button></div>`
        : `<div class="cnav"><button class="btn outline ${i === 0 ? '' : ''}" data-a="cprev" ${i === 0 ? 'style="opacity:.4"' : ''}>${ms('chevron_left')}${tt('முந்தையது', 'Previous')}</button><button class="btn primary" data-a="cnext">${tt('அடுத்தது', 'Next')}${ms('chevron_right')}</button></div>`}</div>`}</div>`;
  }

  /* ── Temples ──────────────────────────────────────────────── */
  temples() {
    const T = D.temples.filter(t => !D.arupadai.includes(t.name)).slice(0, 12);
    return `<div class="screen"><div class="body"><h1 class="page-title">${tt('கோயில்கள்', 'Temples')}</h1>
      <div class="sec-label" style="padding-top:0"><span style="color:var(--ink);font-size:18px">${tt('அறுபடை வீடு', 'Arupadai Veedu')}</span><br>${tt('முருகப் பெருமானின் ஆறு படை வீடுகள்', 'The six abodes of Lord Murugan')}</div>
      <ul class="group">${ABODES.map((a, i) => `<li><button class="row" data-a="tab" data-r="songs"><span class="badge">${i + 1}</span><span><div class="t">${tt(a[0], a[1])}</div><div class="s">${tt(a[2] + ' பாடல்கள்', a[2] + ' songs')}</div></span><span class="end">${ms('chevron_right')}</span></button></li>`).join('')}</ul>
      <div class="sec-label">${tt('அனைத்து கோயில்கள்', 'All temples')}</div>
      <button class="field" style="margin-bottom:10px" data-a="go" data-r="search">${ms('search')}<span>${tt('கோயிலைத் தேடு', 'Find a temple')}</span></button>
      <ul class="group">${T.map(t => `<li><button class="row" data-a="tab" data-r="songs"><span><div class="t">${t.name}</div><div class="s">${tt(t.n + ' பாடல்கள்', t.n + ' songs')}</div></span><span class="end">${ms('chevron_right')}</span></button></li>`).join('')}</ul>
    </div>${this.tabbar()}</div>`;
  }

  /* ── Categories ───────────────────────────────────────────── */
  categories() {
    const C = [[tt('காலை பாராயணம்', 'Morning chanting'), 5], [tt('கந்த சஷ்டி', 'Skanda Sashti'), 8], [tt('செவ்வாய்க்கிழமை', 'Tuesdays'), 3]];
    const body = this.empty
      ? `<div class="empty"><div class="art">${ms('category')}</div><b>${tt('வகைகள் எதுவும் இல்லை', 'No categories yet')}</b><p>${tt('பாடல்களை உங்கள் விருப்பப்படி தொகுக்க ஒரு வகையை உருவாக்குங்கள்.', 'Create a category to group songs the way you like.')}</p><button class="btn primary" data-a="toast" data-v="${tt('புதிய வகை', 'New category')}">${ms('add')}${tt('வகை உருவாக்கு', 'Create category')}</button></div>`
      : `<ul class="group"><li><button class="row" data-a="tab" data-r="songs"><span class="lead">${ms('favorite', true)}</span><span><div class="t">${tt('பிடித்தவை', 'Favorites')}</div></span><span class="end">${this.fav.size}${ms('chevron_right')}</span></button></li></ul>
        <div class="sec-label">${tt('தனிப்பயன் வகைகள்', 'Custom categories')}</div>
        <ul class="group">${C.map(([n, k]) => `<li><button class="row" data-a="tab" data-r="songs"><span class="lead">${ms('folder')}</span><span><div class="t">${n}</div></span><span class="end">${k}${ms('chevron_right')}</span></button></li>`).join('')}</ul>`;
    return `<div class="screen"><div class="body"><h1 class="page-title">${tt('வகைகள்', 'Categories')}</h1>${body}<div style="height:80px"></div></div>
      ${this.empty ? '' : `<button class="fab" data-a="toast" data-v="${tt('புதிய வகை', 'New category')}">${ms('add')}${tt('புதிய வகை', 'New category')}</button>`}${this.tabbar()}</div>`;
  }

  /* ── Library ──────────────────────────────────────────────── */
  library() {
    const d = D.detail, tabs = [['hl', tt('சிறப்பம்சங்கள்', 'Highlights')], ['notes', tt('குறிப்புகள்', 'Notes')], ['links', tt('இணைப்புகள்', 'Links')]];
    let c = '';
    const src = v => `<div class="src">${ms('music_note', false, 'sm')}${nameOf(d)}${v ? ', ' + v : ''}</div>`;
    if (this.lib === 'hl') c = [[d.lines.slice(4, 6), tt('பகுதி 3', 'verse 3')], [d.lines.slice(8, 10), tt('பகுதி 5', 'verse 5')]].map(([ls, v]) => `<div class="hl-card"><q><span>${ls.map(l => l.replace(/\s*\.{3,}\s*/g, ' … ')).join(' ')}</span></q>${src(v)}</div>`).join('');
    else if (this.lib === 'notes') c = this.empty
      ? `<div class="empty"><div class="art">${ms('sticky_note_2')}</div><b>${tt('குறிப்புகள் எதுவும் இல்லை', 'No notes yet')}</b><p>${tt('பாடல் பக்கத்தில் “என் குறிப்பு” என்பதில் உங்கள் எண்ணங்களை எழுதலாம்.', 'Write your thoughts under “My note” on any song page.')}</p></div>`
      : [[tt('கந்த சஷ்டி ஆறு நாளும் இந்தப் பாடலைப் பாராயணம் செய்ய வேண்டும்.', 'Chant this song on all six days of Skanda Sashti.'), nameOf(d)], [tt('சந்தம் கடினம். முதலில் மெதுவாக, தானியங்கி முறையில் 20 வி வைத்துப் பழகு.', 'The tune is tricky. Practise slowly with Auto set to 20 s.'), tt('முத்தைத்தரு', 'Muththaitharu')]]
        .map(([t, s]) => `<div class="hl-card" style="border-left-color:var(--line)"><div style="font-size:17px;line-height:1.6">${t}</div><div class="src">${ms('music_note', false, 'sm')}${s}</div></div>`).join('');
    else c = `<div class="sec-label" style="padding-top:12px">${nameOf(d)}</div><ul class="group">${[['YouTube', tt('சரத்தே யுதித்தாய் பாராயணம்', 'Chanting of this song'), 'youtube.com'], [tt('கௌமாரம்', 'Kaumaram'), tt('விளக்க உரை', 'Explanation'), 'kaumaram.com'], [tt('சொற்பொழிவு', 'Discourse'), tt('கந்த சஷ்டி சிறப்புரை', 'Skanda Sashti talk'), 'example.org']]
      .map(([t, s, dom]) => `<li><button class="row" data-a="dlg" data-v="${dom}"><span class="lead">${ms('link')}</span><span><div class="t">${t}</div><div class="s">${s}, ${dom}</div></span><span class="end">${ms('open_in_new', false, 'sm')}</span></button></li>`).join('')}</ul>`;
    return `<div class="screen"><div class="body"><h1 class="page-title">${tt('தொகுப்பு', 'Library')}</h1>
      <div class="tabs" style="margin-top:0">${tabs.map(([k, l]) => `<button class="${this.lib === k ? 'on' : ''}" data-a="lib" data-v="${k}">${l}</button>`).join('')}</div><div style="height:14px"></div>${c}</div>${this.tabbar()}</div>`;
  }

  /* ── More (settings) ──────────────────────────────────────── */
  more() {
    const seg = (items, cur, act) => `<div class="seg-wide">${items.map(([k, l]) => `<button class="${cur === k ? 'on' : ''}" data-a="${act}" data-v="${k}">${l}</button>`).join('')}</div>`;
    const TH = { light: ['#F0F6EC', '#1E6B3B', '#CFE6D2'], dark: ['#0F1C14', '#7FD08F', '#2D4635'] };
    const tc = (k, l) => `<button class="tcard ${G.theme === k ? 'on' : ''}" data-a="theme" data-v="${k}"><div class="pv" style="background:${TH[k][0]}"><i style="background:${TH[k][1]};width:60%"></i><i style="background:${TH[k][2]};width:85%"></i></div>${l}</button>`;
    return `<div class="screen"><div class="body"><h1 class="page-title">${tt('மேலும்', 'More')}</h1>
      <div class="sec-label" style="padding-top:0">${tt('மொழி', 'Language')}</div>
      <div class="group"><div class="set"><h5>${tt('பயன்பாட்டு மொழி', 'App language')}</h5>${seg([['ta', 'தமிழ்'], ['en', 'English']], G.lang, 'lang')}</div>
        <div class="set"><h5>${tt('பாடல் மொழி', 'Lyrics language')}</h5>${seg([['ta', 'தமிழ்'], ['tr', 'English']], G.lyr, 'lyr')}</div></div>
      <div class="sec-label">${tt('தோற்றம்', 'Appearance')}</div>
      <div class="group"><div class="set"><h5>${tt('கருப்பொருள்', 'Theme')}</h5><div class="themes">${tc('light', tt('ஒளி', 'Light'))}${tc('dark', tt('இருள்', 'Dark'))}<button class="tcard" data-a="toast" data-v="${tt('கணினி இயல்புநிலை', 'System default')}"><div class="pv" style="background:linear-gradient(90deg,#F0F6EC 50%,#0F1C14 50%)"><i style="background:#1E6B3B;width:60%"></i><i style="background:#7FD08F;width:85%"></i></div>${tt('கணினி', 'System')}</button></div></div>
        <div class="set"><h5>${tt('பாடல் எழுத்து அளவு', 'Lyric text size')}</h5><div class="slider"><span style="font-size:15px;font-weight:700">A</span><input type="range" min="0" max="4" value="${G.size}" oninput="App.size(this.value)" aria-label="${tt('எழுத்து அளவு', 'Text size')}"><span style="font-size:24px;font-weight:700">A</span></div><div class="preview">${D.detail.lines[0]}</div></div></div>
      <div class="sec-label">${tt('வாசிப்பு', 'Reading')}</div>
      <div class="group"><div class="row" style="min-height:72px"><span><div class="t" style="font-size:17px">${tt('படிக்கும்போது திரையை எரியவிடு', 'Keep screen on while reading')}</div><div class="s">${tt('பாராயண முறையில் எப்போதும் இவ்வாறே இருக்கும்.', 'Always on in chanting mode.')}</div></span><button class="switch ${this.awake ? 'on' : ''}" data-a="tog" data-v="awake" role="switch" aria-checked="${this.awake}"></button></div></div>
      <div class="sec-label">${tt('நினைவூட்டல்', 'Reminder')}</div>
      <div class="group"><div class="row"><span><div class="t" style="font-size:17px">${tt('தினசரி அறிவிப்பு', 'Daily reminder')}</div><div class="s">${tt('இணையம் இல்லாமல், உங்கள் கைப்பேசியிலேயே', 'Works offline, on your phone only')}</div></span><button class="switch ${this.remind ? 'on' : ''}" data-a="tog" data-v="remind" role="switch" aria-checked="${this.remind}"></button></div>
        ${this.remind ? `<div class="row"><span><div class="t" style="font-size:17px">${tt('நினைவூட்டல் நேரம்', 'Reminder time')}</div></span><span class="timepill">${tt('காலை 8:00', '8:00 AM')}</span></div>` : ''}</div>
      <div class="sec-label">${tt('தரவு மேலாண்மை', 'Your data')}</div>
      <div class="group"><div class="set"><div class="btnrow"><button class="btn outline" data-a="toast" data-v="${tt('இறக்குமதி', 'Import')}">${ms('upload', false, 'sm')}${tt('இறக்குமதி', 'Import')}</button><button class="btn tonal" data-a="toast" data-v="${tt('ஏற்றுமதி வெற்றிகரமாக முடிந்தது', 'Export successful')}">${ms('download', false, 'sm')}${tt('ஏற்றுமதி', 'Export')}</button></div>
        <div class="desc" style="margin-top:10px">${tt('கடைசி தானியங்கி காப்புப்பிரதி: இன்று மாலை 6:49', 'Last automatic backup: today, 6:49 PM')}</div></div></div>
      <div class="sec-label">${tt('பற்றி', 'About')}</div>
      <ul class="group">${[['shield', tt('தனியுரிமைக் கொள்கை', 'Privacy policy'), 'chevron_right'], ['code', tt('மூலக் குறியீடு (GitHub)', 'Source code (GitHub)'), 'open_in_new'], ['favorite', tt('நன்றிகள்', 'Credits'), 'chevron_right']]
        .map(([i, t, e]) => `<li><button class="row"><span class="lead">${ms(i)}</span><span><div class="t" style="font-size:17px">${t}</div></span><span class="end">${ms(e)}</span></button></li>`).join('')}</ul>
      <div class="trust">${ms('lock')}<span>${tt('உங்கள் தரவு உங்கள் கைப்பேசியில் மட்டும். விளம்பரங்கள் இல்லை, கண்காணிப்பு இல்லை.', 'Your data stays on your phone. No ads, no tracking.')}</span></div>
      <div class="vers">${tt('திருப்புகழ் 1.7.0, அயிலவன் அணி', 'Thiruppugazh 1.7.0, Team Ayilavan')}</div></div>${this.tabbar()}</div>`;
  }

  /* ── Search ───────────────────────────────────────────────── */
  search() {
    const q = (this.query || '').trim(), qn = q.toLowerCase().replace(/\s/g, '');
    let R = [];
    if (qn) R = (qn.startsWith('muth') || qn.startsWith('முத்')) ? D.search : D.songs.filter(s => (s.title + (s.en || '') + s.place).toLowerCase().replace(/\s/g, '').includes(qn)).slice(0, 6).map(s => ({ id: s.id, title: s.title, place: s.place, line: '' }));
    const hl = t => (qn.startsWith('muth') ? t.replace(/^(முத்[^\s]*)/, '<mark>$1</mark>') : t);
    return `<div class="screen"><div class="appbar" style="padding-top:2px"><button class="ib" data-a="back" aria-label="${tt('பின்', 'Back')}">${ms('arrow_back')}</button>
        <div class="sfield">${ms('search')}<input data-input="query" value="${(this.query || '').replace(/"/g, '&quot;')}" placeholder="${tt('பாடல், கோயில், வரிகளைத் தேடு', 'Search songs, temples, lyrics')}" aria-label="${tt('தேடு', 'Search')}"><button class="ib" data-a="toast" data-v="${tt('அழிக்கப்பட்டது', 'Cleared')}" aria-label="${tt('அழி', 'Clear')}" style="width:44px;height:44px">${ms('close', false, 'sm')}</button></div></div>
      <div class="chips">${[[tt('தலைப்பு', 'Title'), 1], [tt('பாடல் வரிகள்', 'Lyrics'), 1], [tt('திருத்தலம்', 'Temple'), 1], [tt('கௌமாரம் எண்', 'Kaumaram no.'), 0]].map(([l, on]) => `<span class="chip ${on ? 'on' : ''}">${on ? ms('check', false, 'sm') : ''}${l}</span>`).join('')}</div>
      <div class="body">${qn ? `${qn.startsWith('muthai') ? `<div class="showing">${tt('<b>முத்தைத்தரு</b> க்கான முடிவுகள். ‘' + q + '’ என்று தேடினீர்கள்.', 'Showing results for <b>முத்தைத்தரு</b>. You searched for ‘' + q + '’.')}</div>` : ''}
        <div class="sec-label" style="padding-top:8px">${tt(R.length + ' முடிவுகள்', R.length + ' results')}</div>
        ${R.length ? `<ul class="group">${R.map(r => `<li><button class="row res" data-a="go" data-r="song"><span class="num" style="padding-top:2px">${r.id}</span><span><div class="t">${hl(r.title)}</div><div class="s">${r.place}</div>${r.line ? `<div class="sn">${r.line}</div>` : ''}</span></button></li>`).join('')}</ul>` : `<div class="empty"><div class="art">${ms('search_off')}</div><b>${tt('முடிவுகள் எதுவும் இல்லை.', 'No results found.')}</b></div>`}`
        : `<div class="sec-label" style="padding-top:8px;display:flex;justify-content:space-between">${tt('சமீபத்திய தேடல்கள்', 'Recent searches')}<button style="color:var(--primary);font-weight:600" data-a="toast" data-v="${tt('அழிக்கப்பட்டது', 'Cleared')}">${tt('அழி', 'Clear')}</button></div>
        <ul class="group">${['muthaitharu', 'kandha sashti', 'திருச்செந்தூர்', '642'].map(x => `<li><button class="row" style="min-height:56px"><span class="lead" style="width:32px;height:32px;border-radius:50%">${ms('history', false, 'sm')}</span><span class="t" style="font-size:17px">${x}</span></button></li>`).join('')}</ul>`}</div></div>`;
  }

  overlayHtml() {
    if (!this.overlay) return '';
    if (this.overlay === 'sheet') {
      const R = [[tt('பிடித்தவை', 'Favorites'), 1, 12], [tt('காலை பாராயணம்', 'Morning chanting'), 0, 5], [tt('கந்த சஷ்டி', 'Skanda Sashti'), 1, 8], [tt('செவ்வாய்க்கிழமை', 'Tuesdays'), 0, 3]];
      return `<div class="ov" data-a="close"><div class="sheet"><div class="grab"></div><h3>${tt('வகைகளில் சேர்', 'Add to categories')}</h3><div class="sub">${nameOf(D.detail)}</div>
        ${R.map(([n, on, k]) => `<button class="chk ${on ? 'on' : ''}" role="checkbox" aria-checked="${!!on}"><span class="bx">${ms('check')}</span><b>${n}</b><small>${k}</small></button>`).join('')}
        <button class="chk" style="color:var(--primary)"><span class="bx" style="border-color:var(--primary);color:var(--primary)">${ms('add')}</span><b style="font-weight:600">${tt('புதிய வகை', 'New category')}</b></button>
        <button class="btn primary block" style="margin-top:12px" data-a="close">${tt('முடிந்தது', 'Done')}</button></div></div>`;
    }
    const dom = this.overlay.split(':')[1];
    return `<div class="ov mid" data-a="close"><div class="dlg"><h3>${tt('வெளிப்புற இணைப்பைத் திற', 'Open external link')}</h3>
      <p>${tt('நீங்கள் <b>' + dom + '</b> க்குச் செல்லப்போகிறீர்கள். தொடரவா?', 'You are about to visit <b>' + dom + '</b>. Continue?')}</p>
      <div class="acts"><button class="btn text" data-a="close">${tt('ரத்துசெய்', 'Cancel')}</button><button class="btn primary" data-a="close">${tt('திற', 'Open')}</button></div></div></div>`;
  }
}

