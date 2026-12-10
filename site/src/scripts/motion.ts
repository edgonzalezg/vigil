import gsap from 'gsap';
import { ScrollTrigger } from 'gsap/ScrollTrigger';
import Lenis from 'lenis';

gsap.registerPlugin(ScrollTrigger);

let lenis: Lenis | null = null;
let ctx: gsap.Context | null = null;
const tick = (time: number) => lenis?.raf(time * 1000);

function start() {
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (!reduce) {
    lenis = new Lenis({ lerp: 0.1 });
    lenis.on('scroll', ScrollTrigger.update);
    gsap.ticker.add(tick);
    gsap.ticker.lagSmoothing(0);
  }

  ctx = gsap.context(() => {
    if (reduce) return;

    // Hero: the product rises into frame and settles at full scale.
    gsap.fromTo('[data-hero-shot]', { yPercent: 18, scale: 0.86, rotateX: 18 }, {
      yPercent: 0, scale: 1, rotateX: 0, ease: 'none',
      scrollTrigger: { trigger: '[data-hero]', start: 'top top', end: 'bottom top', scrub: true },
    });
    gsap.to('[data-hero-copy]', {
      opacity: 0, yPercent: -30, ease: 'none',
      scrollTrigger: { trigger: '[data-hero]', start: 'top top', end: '45% top', scrub: true },
    });

    // Statement: words light up as they cross the middle of the screen.
    document.querySelectorAll<HTMLElement>('[data-words]').forEach((el) => {
      gsap.fromTo(el.querySelectorAll('span'), { opacity: 0.16 }, {
        opacity: 1, stagger: 0.08, ease: 'none',
        scrollTrigger: { trigger: el, start: 'top 75%', end: 'bottom 45%', scrub: true },
      });
    });

    gsap.utils.toArray<HTMLElement>('[data-reveal]').forEach((el) => {
      gsap.from(el, {
        y: 40, opacity: 0, duration: 1.1, ease: 'expo.out',
        scrollTrigger: { trigger: el, start: 'top 85%', once: true },
      });
    });
  });
}

function stop() {
  ctx?.revert();
  ctx = null;
  gsap.ticker.remove(tick);
  lenis?.destroy();
  lenis = null;
}

export function mountMotion() {
  document.addEventListener('astro:page-load', start);
  document.addEventListener('astro:before-swap', stop);
}
