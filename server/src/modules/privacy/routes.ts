import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { PRIVACY_TEXT } from './text.js';

const SECTIONS = ['Collect', 'Use', 'Share', 'Keep', 'Choices', 'Security', 'Contact'] as const;

const esc = (s: string) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

/** A body is either all "• " bullet lines or plain paragraphs. */
function body(text: string): string {
  const lines = text.split('\n');
  return lines.every((l) => l.startsWith('• '))
    ? `<ul>${lines.map((l) => `<li>${esc(l.slice(2))}</li>`).join('')}</ul>`
    : lines.map((l) => `<p>${esc(l)}</p>`).join('');
}

/** The in-app privacy policy as a public page, the URL App Store Connect asks for (plan 14). */
export function privacyPage(lang: 'ar' | 'en'): string {
  const t = PRIVACY_TEXT[lang];
  const other = lang === 'ar' ? '<a href="?lang=en" lang="en">English</a>' : '<a href="?lang=ar" lang="ar">العربية</a>';
  const sections = SECTIONS.map((s) => `<h2>${esc(t[`privacy${s}Title` as const])}</h2>${body(t[`privacy${s}Body` as const])}`).join('\n');
  return `<!doctype html>
<html lang="${lang}" dir="${lang === 'ar' ? 'rtl' : 'ltr'}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>MRJ – ${esc(t.privacyTitle)}</title>
<style>
body { margin: 0; background: #231F20; color: #FFFFFF; font: 16px/1.8 Cairo, "Segoe UI", Tahoma, sans-serif; }
main { max-width: 720px; margin: 0 auto; padding: 24px 20px 48px; }
h1 { color: #FFF100; margin: 8px 0; }
h2 { color: #FFF100; font-size: 1.15em; margin: 28px 0 8px; }
a { color: #F6921E; }
nav { text-align: end; }
.muted { opacity: .7; }
ul { padding-inline-start: 1.2em; }
</style>
</head>
<body><main>
<nav>${other}</nav>
<h1>${esc(t.privacyTitle)}</h1>
<p>${esc(t.privacyIntro)}</p>
<p class="muted">${esc(t.privacyUpdated)}</p>
${sections}
</main></body>
</html>
`;
}

export async function privacyRoutes(app: FastifyInstance) {
  app.get('/privacy', async (req, reply) => {
    const { lang } = z.object({ lang: z.enum(['ar', 'en']).default('ar') }).parse(req.query);
    return reply.header('Content-Type', 'text/html; charset=utf-8').header('Cache-Control', 'public, max-age=3600').send(privacyPage(lang));
  });
}
