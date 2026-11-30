type Environment = Record<string, string | boolean | undefined>;
export type SupabaseConfig =
  | { mode: 'supabase'; url: string; key: string }
  | { mode: 'demo' }
  | { mode: 'error'; error: string };

export function readSupabaseConfig(env: Environment): SupabaseConfig {
  const value = (name: string) => String(env[name] ?? '').trim();
  const url = value('VITE_SUPABASE_URL');
  const key = value('VITE_SUPABASE_PUBLISHABLE_KEY') || value('VITE_SUPABASE_ANON_KEY');
  const fail = (error: string): SupabaseConfig => ({ mode: 'error', error });
  if (!url && !key && value('VITE_DEMO_MODE') === 'true') return { mode: 'demo' };
  if (!url || !key) return fail('Supabase-Konfiguration fehlt: In .env.local im Projektordner VITE_SUPABASE_URL und VITE_SUPABASE_PUBLISHABLE_KEY (alternativ VITE_SUPABASE_ANON_KEY) setzen. NEXT_PUBLIC_-Variablen funktionieren in Vite nicht. Danach den Entwicklungsserver neu starten bzw. die App neu bauen.');
  try {
    const parsed = new URL(url);
    if (!['https:', 'http:'].includes(parsed.protocol) || parsed.username || parsed.password || parsed.search || parsed.hash || parsed.pathname !== '/') throw Error();
    if (parsed.protocol !== 'https:' && !['localhost', '127.0.0.1', '[::1]'].includes(parsed.hostname)) throw Error();
  } catch {
    return fail('VITE_SUPABASE_URL ist ungültig. Bitte die HTTPS-Projekt-URL aus Supabase verwenden.');
  }
  if (!/^sb_publishable_[A-Za-z0-9_-]+$/.test(key)) {
    try {
      const parts = key.split('.');
      const payload = JSON.parse(atob(parts[1].replace(/-/g, '+').replace(/_/g, '/')));
      if (parts.length !== 3 || payload.role !== 'anon') throw Error();
    } catch {
      return fail('Ungültiger Supabase-Client-Key. Nur einen Publishable Key (sb_publishable_…) oder den bisherigen anon-Key verwenden. Secret- und service_role-Keys sind im Frontend unzulässig.');
    }
  }
  return { mode: 'supabase', url: url.replace(/\/$/, ''), key };
}

export async function checkSupabaseConnection(config: Extract<SupabaseConfig, { mode: 'supabase' }>, request: typeof fetch = fetch) {
  let response: Response;
  try {
    response = await request(`${config.url}/auth/v1/settings`, {
      headers: { apikey: config.key }, signal: AbortSignal.timeout(10000),
    });
  } catch {
    throw Error('Supabase ist nicht erreichbar. Bitte Internetverbindung und Projekt-URL prüfen und sicherstellen, dass das Projekt aktiv ist.');
  }
  if (!response.ok) throw Error(response.status === 401 || response.status === 403
    ? 'Supabase lehnt den API-Key ab. Bitte prüfen, ob Projekt-URL und öffentlicher Key zum selben Projekt gehören.'
    : `Supabase-Verbindung fehlgeschlagen (HTTP ${response.status}). Bitte den Projektstatus prüfen.`);
}

export function loginError(error: { code?: string; status?: number }): string {
  if (error.code === 'invalid_credentials') return 'E-Mail oder Passwort ist falsch.';
  if (error.code === 'email_not_confirmed') return 'Die E-Mail-Adresse ist noch nicht bestätigt.';
  if (error.status === 429) return 'Zu viele Anmeldeversuche. Bitte später erneut versuchen.';
  return 'Anmeldung fehlgeschlagen. Bitte Zugangsdaten, Verbindung und Supabase-Konfiguration prüfen.';
}
