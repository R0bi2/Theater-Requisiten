import { defineConfig, loadEnv } from 'vite';
import { readSupabaseConfig } from './src/supabase-config';

export default defineConfig(({ command, mode }) => {
  const config = readSupabaseConfig(loadEnv(mode, process.cwd(), 'VITE_'));
  // Reject invalid credentials before they can be bundled into a deployable build.
  if (command === 'build' && config.mode === 'error') throw Error(config.error);
  return { base: './' };
});
