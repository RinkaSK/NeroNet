// The saved light/dark mode, applied before the console loads (no flash). A file of its own:
// the Content-Security-Policy allows scripts from this site only, no inline script.
try {
  var p = JSON.parse(localStorage.getItem('neronet.console.visual.v1') || '{}');
  var dark = p.mode === 'dark' || (p.mode === 'system' && matchMedia('(prefers-color-scheme: dark)').matches);
  var r = document.documentElement;
  r.dataset.consoleMode = dark ? 'dark' : 'light';
  r.dataset.consoleMotion = String(p.motion !== false);
  r.classList.toggle('dark', dark); r.classList.toggle('light', !dark);
  r.style.colorScheme = dark ? 'dark' : 'light';
  r.style.background = dark ? '#241e21' : '#faf6ef';
} catch (_) {}
