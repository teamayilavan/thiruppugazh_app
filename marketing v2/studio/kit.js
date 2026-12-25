// Shared by the store pictures, posters and videos.
const q = new URLSearchParams(location.search), lang = q.get('lang') || 'ta', ta = lang === 'ta';
const L = (a, b) => (ta ? a : b);
const SCREENS = '../capture/screens/';
const pos = {}; // card positions, by picture
async function load(names) {
	await Promise.all(names.map(async (n) => (pos[n] = await (await fetch(`${SCREENS}${n}.json`)).json())));
}
const S = (n, theme = 'light') => `${lang}-${theme}/${n}`;
const px = (o) => Object.entries(o).map(([k, v]) => `${k}:${typeof v === 'number' && !/opacity|z-index/.test(k) ? v + 'px' : v}`).join(';');

/** A phone showing one of the app's screens; w is its outer width. */
function phone(shot, w, css = {}, more = '', cls = '') {
	const b = w * 0.026;
	return `<div class="phone ${cls}" style="${px({ width: w, height: (w - 2 * b) * (2400 / 1080) + 2 * b, 'border-width': b, 'border-radius': w * 0.115, ...css })}"><img src="${SCREENS}${shot}.png">${more}</div>`;
}
/** The rectangle of the card whose text matches. */
function rect(shot, re, pad = 0) {
	const c = pos[shot].find((n) => re.test(n[0]));
	if (!c) throw Error(`${shot}: no card ${re} in ${pos[shot].map((n) => n[0]).join(' | ')}`);
	return [c[1] - pad, c[2] - pad, c[3] + 2 * pad, c[4] + 2 * pad];
}
/** A piece cut out of a screen and enlarged to width w. */
function crop(shot, [x, y, cw, ch], w, css = {}, cls = '') {
	const k = w / cw;
	return `<div class="crop ${cls}" style="${px({ width: w, height: ch * k, background: `url(${SCREENS}${shot}.png)`, 'background-size': `${1080 * k}px auto`, 'background-position': `${-x * k}px ${-y * k}px`, 'border-radius': 44 * k, ...css })}"></div>`;
}
const mascot = (n, css, cls = '') => `<img class="m ${cls}" src="art/mascot/${n}.webp" style="${px({ filter: 'drop-shadow(0 18px 22px #0004)', ...css })}">`;
const rays = (color, css = {}) => `<div class="rays" style="${px({ background: `repeating-conic-gradient(${color} 0 6deg, transparent 6deg 12deg)`, ...css })}"></div>`;
/** A question answered rightly, "next line" if there is one: add ask, pick or right. */
const RIGHT = L('சரி', 'Right');
const quizAt = () => {
	const ok = Object.keys(pos).sort().filter((n) => n.startsWith(S('quiz/')) && n.endsWith('-right') && pos[n].some((c) => c[0].trim() === RIGHT));
	return (ok.find((n) => pos[n].some((c) => c[0].includes(L('அடுத்த வரி எது?', 'Which line comes next?')))) || ok[0]).replace(/right$/, '');
};
const rightCard = (shot) => pos[shot].find((c) => c[0].startsWith(RIGHT + '. ') && c[3] > 700).slice(1);
/** The line being read on the Listen page. */
const readLine = () => pos[S('listen')].filter((c) => c[3] > 1000)[1].slice(1);
const ICON = '../../assets/icons/icon.png', HERO = '../../assets/images/hero.png';
const settled = async () => {
	await Promise.all(['800 90px Anek', '600 50px Anek', '750 50px Anek'].map((f) => document.fonts.load(f, 'அaā')));
	await Promise.all([...document.images].map((i) => i.decode()));
	const urls = new Set([...document.querySelectorAll('.crop')].map((c) => c.style.backgroundImage.slice(5, -2)));
	await Promise.all([...urls].map((u) => { const i = new Image(); i.src = u; return i.decode(); }));
};
