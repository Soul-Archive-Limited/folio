/**
 * The home page's month: choosing a day turns the page to it, forwards or back. One tab stop with
 * arrow keys between the days that have a page. Without motion the page simply changes.
 */
const root = document.querySelector<HTMLElement>('[data-month]');
if (root) {
  const reduce = matchMedia('(prefers-reduced-motion: reduce)');
  const buttons = [...root.querySelectorAll<HTMLButtonElement>('[data-date]')];
  const pages = new Map([...root.querySelectorAll<HTMLElement>('[data-page]')].map((el) => [el.dataset.page!, el]));
  let open = buttons.findIndex((b) => b.getAttribute('aria-pressed') === 'true');

  /** Ends any turn still running, so quick clicks never stack pages. */
  const settle = () => {
    for (const [day, el] of pages) {
      el.classList.remove('is-leaving', 'is-back');
      el.hidden = day !== buttons[open].dataset.date;
    }
  };

  const show = (next: number) => {
    if (next === open) return;
    const from = pages.get(buttons[open].dataset.date!)!;
    const to = pages.get(buttons[next].dataset.date!)!;
    const forward = next > open;
    open = next;
    settle();
    buttons.forEach((b, i) => { b.setAttribute('aria-pressed', String(i === open)); b.tabIndex = i === open ? 0 : -1; });
    if (reduce.matches) return;
    from.hidden = false;
    const moving = forward ? from : to;
    moving.classList.add(forward ? 'is-leaving' : 'is-back');
    moving.addEventListener('animationend', settle, { once: true });
  };

  buttons.forEach((button, i) => {
    button.addEventListener('click', () => show(i));
    button.addEventListener('keydown', (e) => {
      const step = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      const to = e.key === 'Home' ? 0 : e.key === 'End' ? buttons.length - 1 : step ? i + step : -1;
      if (to < 0 || to >= buttons.length) return;
      e.preventDefault();
      show(to);
      buttons[to].focus();
    });
  });
}
