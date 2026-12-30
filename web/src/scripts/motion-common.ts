/**
 * Motion shared by every marketing page: scroll reveals and looping illustrations. No library —
 * an IntersectionObserver and CSS transitions (they run off the main thread).
 */
const reduce = () => matchMedia('(prefers-reduced-motion: reduce)').matches;

export function enableReveals() {
  if (reduce()) return;
  document.documentElement.classList.add('js-motion');
  const items = document.querySelectorAll<HTMLElement>('[data-reveal]');
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) {
      if (!e.isIntersecting) continue;
      e.target.classList.add('is-in');
      io.unobserve(e.target);
    }
  }, { rootMargin: '0px 0px -8% 0px' });
  items.forEach((el) => io.observe(el));
}

/** Looping illustrations ([data-play]) run only while on screen. */
export function enablePlay() {
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) e.target.classList.toggle('is-playing', e.isIntersecting);
  });
  document.querySelectorAll('[data-play]').forEach((el) => io.observe(el));
}
