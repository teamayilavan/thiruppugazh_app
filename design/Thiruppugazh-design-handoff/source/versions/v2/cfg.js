const CFG = {
  file: 'Thiruppugazh-v2.html', home: 'songs',
  versions: [['Thiruppugazh-v1.html', 'v1 Manuscript'], ['Thiruppugazh-v2.html', 'v2 Calm'], ['Thiruppugazh-v3.html', 'v3 Serene'], ['Thiruppugazh-v3-fab.html', 'v3 Fab (archive)'], ['Thiruppugazh-v4.html', 'v4 Sannidhi']],
  title: 'Thiruppugazh v2: Calm', tagline: 'The same app, calmer and clearer. Same five tabs.',
  keep: ['route', 'stack', 'seg', 'lib', 'ci', 'auto', 'playing', 'pace', 'showTune', 'fav', 'awake', 'remind', 'query', 'empty'],
  h1: () => tt('அதே செயலி. தெளிவாக, அமைதியாக.', 'The same app, made calmer and clearer'),
  intro: 'This version keeps the app exactly as familiar as it is today (same five tabs, same labels, same order) and polishes it: labeled buttons instead of mystery icons, larger text and tap targets, one green accent, and nothing floating over the lyrics.',
  principles: [['Nothing to relearn', 'Same five tabs, same labels, same order. Songs is home.'], ['One main action per screen', 'Start chanting on a song, Next on a verse, New category on the list. Always labeled.'], ['Easy to read and tap', 'Body text 16 px and up, 48 px tap targets, contrast 4.5:1 or better in light and dark.'], ['One colour', 'The app\'s forest green. Yellow appears only where you highlight a line.'], ['Nothing floats over the lyrics', 'Buttons live in bars and lists, so words are never covered.'], ['Calm by default', 'No decoration. Motion is small feedback only, and reduced motion is respected.']],
  dsNote: 'tokens that map to Flutter',
  tips: ['Open a song, then tap <b>Start chanting</b>. Switch to <b>Auto</b> to see the timer ring.', 'On a song, change <b>Lyrics / Word split / Meaning</b>, or tap <b>English</b> for Roman script.', 'Tap the heart or the list button; tap a link chip to see the confirm dialog.', 'In <b>More</b>, change language, theme and text size; everything updates.'],
  screens: SCREENS,
  ds(host) {
    const P = [['Background', '--bg', '#F0F6EC', '#0F1C14'], ['Surface', '--surface', '#FFFFFF', '#17271D'], ['Tonal', '--tonal', '#E2EDDD', '#1F3326'], ['Line', '--line', '#D3DFCE', '#2D4635'],
      ['Text', '--ink', '#14261A', '#E8F0E6'], ['Text 2', '--ink-2', '#3E5143', '#BCCABD'], ['Text 3', '--ink-3', '#586B5D', '#97A99A'], ['Primary', '--primary', '#1E6B3B', '#7FD08F'], ['Primary soft', '--primary-soft', '#CFE6D2', '#24543A'], ['Highlighter', '--hl', '#FFE7A0', '#6A5A14']];
    const card = th => `<div class="ds-card" data-theme="${th}" style="font-family:var(--font)"><div style="font-size:20px;font-weight:700;margin-bottom:12px">${th === 'light' ? 'Light' : 'Dark'}</div>
      <div class="swatches">${P.map(p => `<div class="sw" style="background:var(${p[1]});color:${['--ink', '--primary'].includes(p[1]) ? 'var(--bg)' : 'var(--ink)'}"><b>${p[0]}</b>${th === 'light' ? p[2] : p[3]}</div>`).join('')}</div>
      <div style="margin-top:20px"><div style="font-size:28px;font-weight:700">சரத்தே யுதித்தாய்</div><div style="font-size:18px;line-height:1.85">சரத்தே யுதித்தா யுரத்தே குதித்தே</div></div>
      <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:16px;align-items:center"><span class="btn primary">${ms('play_arrow', true)}Primary</span><span class="btn tonal">Tonal</span><span class="btn outline">Outline</span><span class="chip on">${ms('check', false, 'sm')}Selected</span><span class="switch on" style="margin:0"></span></div></div>`;
    host.innerHTML = `<div class="ds-row">${card('light')}${card('dark')}</div>`;
  },
};
