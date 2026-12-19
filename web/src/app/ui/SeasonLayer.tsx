import { useEffect, useRef } from 'react';
import type { Season } from '../lib/season.ts';

const random = (i: number, salt: number) => { const x = Math.sin((i * 127 + salt * 311) * 12.9898) * 43758.5453; return x - Math.floor(x); };

/**
 * Classic's seasonal layer, as `SeasonalLayer.swift`: blossom in spring, a warm glow in summer,
 * rain in the monsoon, leaves in autumn, snow in winter. A dozen small shapes in the top third,
 * 20 frames a second at most; off with reduced motion and while the tab is hidden.
 */
export function SeasonLayer({ season }: { season: Season }) {
  const canvas = useRef<HTMLCanvasElement>(null);
  useEffect(() => {
    const el = canvas.current;
    const ctx = el?.getContext('2d');
    if (!el || !ctx || matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    let frame = 0;
    let last = 0;
    const dark = () => document.documentElement.dataset.theme === 'dark'
      || (!document.documentElement.dataset.theme && matchMedia('(prefers-color-scheme: dark)').matches);
    const draw = (now: number) => {
      frame = requestAnimationFrame(draw);
      if (document.hidden || now - last < 50) return;
      last = now;
      const ratio = devicePixelRatio || 1;
      const width = el.clientWidth;
      const height = el.clientHeight;
      if (el.width !== width * ratio) { el.width = width * ratio; el.height = height * ratio; }
      ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
      ctx.clearRect(0, 0, width, height);
      const time = now / 1000;
      if (season === 'summer') {
        const r = width * 0.75 * (0.85 + 0.15 * Math.sin(time / 6));
        const glow = ctx.createRadialGradient(width * 0.85, height * 0.1, 0, width * 0.85, height * 0.1, r);
        glow.addColorStop(0, 'rgb(250 209 133 / 0.35)');
        glow.addColorStop(1, 'rgb(250 209 133 / 0)');
        ctx.fillStyle = glow;
        ctx.fillRect(0, 0, width, height);
        ctx.fillStyle = 'rgb(250 209 133 / 0.6)';
        for (let i = 0; i < 6; i++) {
          const p = (time * (6 + 4 * random(i, 1)) / height + random(i, 2)) % 1;
          ctx.beginPath();
          ctx.arc(random(i, 5) * width + Math.sin(time / 4 + i) * 10, height * (1 - p), 1.5, 0, Math.PI * 2);
          ctx.fill();
        }
        return;
      }
      for (let i = 0; i < 12; i++) {
        const speed = season === 'monsoon' ? 140 + 60 * random(i, 1) : season === 'winter' ? 10 + 8 * random(i, 1) : 14 + 10 * random(i, 1);
        const travel = height + 40;
        const p = (time * speed / travel + random(i, 2)) % 1;
        const sway = season === 'monsoon' ? 0 : Math.sin(time / (3 + 2 * random(i, 3)) + random(i, 4) * 6) * 14;
        const x = random(i, 5) * width + sway + p * (season === 'monsoon' ? 30 : 22);
        const size = 3 + 4 * random(i, 6);
        ctx.save();
        ctx.translate(x, p * travel - 20);
        ctx.beginPath();
        if (season === 'spring') {
          ctx.rotate(time / 4 + random(i, 7) * 6);
          ctx.ellipse(0, 0, size, size / 2, 0, 0, Math.PI * 2);
          ctx.fillStyle = 'rgb(237 189 230 / 0.55)';
          ctx.fill();
        } else if (season === 'autumn') {
          ctx.rotate(time / 3 + random(i, 7) * 6);
          ctx.moveTo(-size * 1.2, 0);
          ctx.quadraticCurveTo(0, -size * 1.1, size * 1.2, 0);
          ctx.quadraticCurveTo(0, size * 1.1, -size * 1.2, 0);
          ctx.fillStyle = `rgb(214 ${Math.round((0.44 + random(i, 8) * 0.26) * 255)} 56 / 0.42)`;
          ctx.fill();
        } else if (season === 'winter') {
          ctx.arc(0, 0, size / 2, 0, Math.PI * 2);
          ctx.fillStyle = dark() ? 'rgb(255 255 255 / 0.7)' : 'rgb(158 168 235 / 0.6)';
          ctx.fill();
        } else {
          ctx.moveTo(0, 0);
          ctx.lineTo(-4, 14 + size * 2);
          ctx.strokeStyle = dark() ? 'rgb(255 255 255 / 0.35)' : 'rgb(82 97 204 / 0.36)';
          ctx.lineWidth = 1.2;
          ctx.lineCap = 'round';
          ctx.stroke();
        }
        ctx.restore();
      }
    };
    frame = requestAnimationFrame(draw);
    return () => cancelAnimationFrame(frame);
  }, [season]);
  return <canvas ref={canvas} className="season-layer" aria-hidden="true" />;
}
