/**
 * Vercel 빌드 시 Environment Variables로 config.js 생성
 * SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_ENABLED(optional)
 */
const fs = require('fs');
const path = require('path');

const url = (process.env.SUPABASE_URL || '').trim();
const anonKey = (process.env.SUPABASE_ANON_KEY || '').trim();
const enabledEnv = (process.env.SUPABASE_ENABLED || '').trim().toLowerCase();
const enabled =
  enabledEnv === 'true' ||
  enabledEnv === '1' ||
  (enabledEnv === '' && !!url && !!anonKey && !url.includes('YOUR_PROJECT'));

const out = `// Generated at build time — do not edit on Vercel manually
window.SUPABASE_CONFIG = {
  url: ${JSON.stringify(url || 'https://YOUR_PROJECT.supabase.co')},
  anonKey: ${JSON.stringify(anonKey || 'YOUR_ANON_KEY')},
  enabled: ${enabled ? 'true' : 'false'}
};
`;

const target = path.join(__dirname, '..', 'config.js');
fs.writeFileSync(target, out, 'utf8');
console.log(`[write-config] config.js written (enabled=${enabled})`);
