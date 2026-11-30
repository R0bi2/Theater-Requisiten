import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createClient } from '@supabase/supabase-js';
import { loadEnv } from 'vite';
import { readFileSync, existsSync } from 'node:fs';
import { readSupabaseConfig, checkSupabaseConnection, loginError } from '../src/supabase-config.ts';
import { writeFile, unlink } from 'node:fs/promises';
import ts from 'typescript';
import React from 'react';
import { renderToStaticMarkup } from 'react-dom/server';

const env = { VITE_SUPABASE_URL: 'https://example.supabase.co', VITE_SUPABASE_PUBLISHABLE_KEY: 'sb_publishable_test' };
const jwt = role => `eyJhbGciOiJIUzI1NiJ9.${Buffer.from(JSON.stringify({ role })).toString('base64url')}.signature`;

test('loads the real .env.local under the Vite variable names without logging values', { skip: !existsSync('.env.local') }, () => {
  assert.equal(readSupabaseConfig(loadEnv('development', process.cwd(), 'VITE_')).mode, 'supabase');
  assert.match(readFileSync('.gitignore', 'utf8'), /^\.env\.local$/m);
});

test('accepts publishable and legacy anon keys, preferring publishable', () => {
  assert.equal(readSupabaseConfig(env).mode, 'supabase');
  assert.equal(readSupabaseConfig({ ...env, VITE_SUPABASE_ANON_KEY: jwt('service_role') }).key, env.VITE_SUPABASE_PUBLISHABLE_KEY);
  assert.equal(readSupabaseConfig({ VITE_SUPABASE_URL: env.VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY: jwt('anon') }).mode, 'supabase');
});

test('missing, Next.js, partial and invalid config never silently selects demo', () => {
  for (const value of [{}, { NEXT_PUBLIC_SUPABASE_URL: env.VITE_SUPABASE_URL },
    { VITE_SUPABASE_URL: env.VITE_SUPABASE_URL }, { VITE_DEMO_MODE: 'true', VITE_SUPABASE_URL: env.VITE_SUPABASE_URL },
    { ...env, VITE_SUPABASE_URL: 'bad' }, { ...env, VITE_SUPABASE_URL: 'http://remote.example' },
    { ...env, VITE_SUPABASE_URL: 'https://user:password@example.com' }]) {
    assert.equal(readSupabaseConfig(value).mode, 'error');
  }
  assert.equal(readSupabaseConfig({ VITE_DEMO_MODE: 'true' }).mode, 'demo');
  assert.equal(readSupabaseConfig({ ...env, VITE_DEMO_MODE: 'true' }).mode, 'supabase');
});

test('rejects secrets and service-role JWTs with no key disclosure', () => {
  for (const key of ['sb_secret_private', jwt('service_role'), 'invalid-key']) {
    const result = readSupabaseConfig({ ...env, VITE_SUPABASE_PUBLISHABLE_KEY: key });
    assert.equal(result.mode, 'error');
    assert.ok(!result.error.includes(key));
  }
});

test('connection probe sends public apikey and reports safe errors', async () => {
  const config = readSupabaseConfig(env);
  await checkSupabaseConnection(config, async (url, options) => {
    assert.equal(url, `${env.VITE_SUPABASE_URL}/auth/v1/settings`);
    assert.equal(options.headers.apikey, env.VITE_SUPABASE_PUBLISHABLE_KEY);
    assert.ok(options.signal);
    return new Response('{}');
  });
  await assert.rejects(checkSupabaseConnection(config, async () => new Response('', { status: 401 })), /API-Key/);
  await assert.rejects(checkSupabaseConnection(config, async () => new Response('', { status: 503 })), /HTTP 503/);
  await assert.rejects(checkSupabaseConnection(config, async () => { throw Error('sensitive transport detail'); }), /nicht erreichbar/);
});

test('SDK password login, session and atomic save use Supabase endpoints (mock transport)', async () => {
  const calls = [];
  const client = createClient(env.VITE_SUPABASE_URL, env.VITE_SUPABASE_PUBLISHABLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    global: { fetch: async (url, options) => {
      const route = new URL(url).pathname;
      calls.push({ route, options });
      if (route === '/auth/v1/token') return Response.json({
        access_token: jwt('authenticated'), refresh_token: 'test-refresh', token_type: 'bearer', expires_in: 3600,
        user: { id: '00000000-0000-4000-8000-000000000001', email: 'test@example.com' },
      });
      if (route === '/rest/v1/rpc/save_prop') return Response.json('00000000-0000-4000-8000-000000000002');
      throw Error('Unexpected endpoint');
    } },
  });
  const login = await client.auth.signInWithPassword({ email: 'test@example.com', password: 'test-only' });
  assert.equal(login.error, null);
  assert.equal((await client.auth.getSession()).data.session.user.id, login.data.user.id);
  const payload = { p: { id: null, name: 'Test', priority: 'Optional', status: 'Offen' }, assignees: [], expected_revision: 0 };
  const saved = await client.rpc('save_prop', payload);
  assert.equal(saved.error, null);
  assert.equal(new Headers(calls[0].options.headers).get('apikey'), env.VITE_SUPABASE_PUBLISHABLE_KEY);
  assert.match(new Headers(calls[1].options.headers).get('authorization'), /^Bearer /);
  assert.deepEqual(JSON.parse(calls[1].options.body), payload);
});

test('login messages explain credentials, confirmation and rate limits safely', () => {
  assert.match(loginError({ code: 'invalid_credentials' }), /Passwort/);
  assert.match(loginError({ code: 'email_not_confirmed' }), /bestätigt/);
  assert.match(loginError({ status: 429 }), /später/);
});

test('React renders configuration errors without demo data and a real login form after startup', async () => {
  for (const [config, expected] of [[{}, /Supabase-Konfiguration fehlerhaft/], [env, /autoComplete="current-password"/]]) {
    // Render the actual component after startup; effects/network are tested separately.
    const source = readFileSync('src/main.tsx', 'utf8')
      .replace("import './style.css';", '')
      .replace("from './imported-props'", "from '../src/imported-props.ts'")
      .replace("from './supabase-config'", "from '../src/supabase-config.ts'")
      .replace("from './prop-errors'", "from '../src/prop-errors.ts'")
      .replace('import.meta.env', JSON.stringify(config))
      .replace('[ready,setReady]=useState(!db)', '[ready,setReady]=useState(true)')
      .replace("createRoot(document.getElementById('root')!).render(<App/>);", 'export {App};');
    const output = ts.transpileModule(source, { compilerOptions: { jsx: ts.JsxEmit.ReactJSX, module: ts.ModuleKind.ESNext, target: ts.ScriptTarget.ES2022 } }).outputText;
    const file = new URL(`./.render-${crypto.randomUUID()}.mjs`, import.meta.url);
    try {
      await writeFile(file, output);
      const { App } = await import(file.href);
      const html = renderToStaticMarkup(React.createElement(App));
      assert.match(html, expected);
      assert.doesNotMatch(html, /Lokaler Demomodus|Requisite hinzufügen/);
      if (config.VITE_SUPABASE_URL) assert.match(html, /<form[^>]*class="panel login"/);
    } finally { await unlink(file); }
  }
});

 test('priority schema errors identify the required migration', async () => { const {propSaveError}=await import('../src/prop-errors.ts'); assert.match(propSaveError({code:'23514'}),/20261126_asap_priority.sql/);assert.match(propSaveError({code:'42501'}),/public.members/); });
