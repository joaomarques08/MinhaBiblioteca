// Os dois valores ficam no painel do Supabase:
// Project Settings > API
class SupabaseConfig {
  static const String url = 'https://gwuariqmrxejjaxndgnd.supabase.co';
  static const String anonKey =
      'sb_publishable_1FLxyf-fszM5xgu1ie4sxg_HnW0knAF';

  // No celular, o SQLite funciona mesmo sem configurar o Supabase.
  static bool get configurado {
    return url.startsWith('https://') && !anonKey.startsWith('COLE_AQUI');
  }
}
