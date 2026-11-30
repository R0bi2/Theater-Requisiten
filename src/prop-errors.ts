export function propSaveError(error: { code?: string; message?: string }): string {
  if (error.code === '23514') return 'Diese Priorität ist in Supabase noch nicht freigeschaltet. Bitte supabase/migrations/20261126_asap_priority.sql einmal im Supabase SQL-Editor ausführen und anschließend erneut auswählen.';
  if (error.code === '42501') return 'Keine Schreibberechtigung. Bitte prüfen, ob dein Benutzer in public.members eingetragen ist.';
  return error.message || 'Änderung konnte nicht gespeichert werden. Bitte Verbindung prüfen und erneut versuchen.';
}
