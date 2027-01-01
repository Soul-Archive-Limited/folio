/** The Features page: phones that stay while the words scroll (Story.astro) and the carousel (Deck.astro). */
for (const story of document.querySelectorAll<HTMLElement>('[data-story]')) {
  const steps = [...story.querySelectorAll<HTMLElement>('[data-step]')];
  const phone = story.querySelector<HTMLElement>('[data-story-phone]')!;
  const layers = [...phone.querySelectorAll<HTMLElement>('.layer')];
  const show = (active: number) => {
    steps.forEach((el, i) => el.classList.toggle('is-active', i === active));
    layers.forEach((el, i) => el.classList.toggle('is-shown', i <= active));
    phone.style.setProperty('--tint', steps[active].style.getPropertyValue('--tint'));
    phone.style.setProperty('--turn', `${(active % 2 ? 11 : -13) * (story.classList.contains('flip') ? -1 : 1)}deg`);
  };
  show(0);
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) show(steps.indexOf(e.target as HTMLElement));
  }, { rootMargin: '-50% 0px -50% 0px' });
  steps.forEach((el) => io.observe(el));
}

for (const deck of document.querySelectorAll<HTMLElement>('[data-deck]')) {
  const list = deck.querySelector<HTMLElement>('[data-deck-cards]')!;
  const nav = deck.querySelector<HTMLElement>('[data-deck-nav]')!;
  const cards = [...list.children] as HTMLElement[];
  const names = [...nav.querySelectorAll<HTMLButtonElement>('[data-deck-to]')];
  const wide = matchMedia('(min-width: 901px)');
  let front = 0;

  const place = () => {
    const on = wide.matches;
    deck.classList.toggle('is-deck', on);
    nav.hidden = !on;
    if (on) list.removeAttribute('tabindex'); else list.tabIndex = 0;
    cards.forEach((card, i) => {
      // The short way round, so the row never runs out on one side.
      const half = cards.length / 2;
      const offset = ((i - front + half + cards.length) % cards.length) - half;
      const away = Math.abs(offset);
      card.style.setProperty('--o', String(offset));
      card.style.setProperty('--a', String(away));
      card.style.setProperty('--seen', away > 2 ? '0' : '1');
      card.classList.toggle('is-front', offset === 0);
      if (on && offset !== 0) card.setAttribute('aria-hidden', 'true'); else card.removeAttribute('aria-hidden');
    });
    names.forEach((b, i) => b.setAttribute('aria-pressed', String(i === front)));
  };
  const go = (to: number) => { front = (to + cards.length) % cards.length; place(); };

  names.forEach((b, i) => b.addEventListener('click', () => go(i)));
  nav.querySelectorAll<HTMLButtonElement>('[data-deck-step]').forEach((b) => b.addEventListener('click', () => go(front + Number(b.dataset.deckStep))));
  cards.forEach((card, i) => card.querySelector('.phone')?.addEventListener('click', () => { if (wide.matches) go(i); }));
  wide.addEventListener('change', place);
  place();
}
