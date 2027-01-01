/** The website's mode: the visitor's choice (ThemeScript.astro), or else the device's. */
const system = matchMedia('(prefers-color-scheme: dark)');

export const isDark = () => {
  const chosen = document.documentElement.dataset.theme;
  return chosen ? chosen === 'dark' : system.matches;
};

/** Calls back whenever the mode may have changed. Returns a cleanup. */
export function onThemeChange(callback: () => void): () => void {
  addEventListener('site-theme', callback);
  return () => removeEventListener('site-theme', callback);
}
