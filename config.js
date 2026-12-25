// Configuration de la base de données Supabase.
// Supabase > Project Settings > API (ou « Connect ») : copier « Project URL » et la clé « anon public ».
// La clé « anon public » est faite pour être visible : la sécurité est assurée par les règles de supabase.sql.
// Ne JAMAIS mettre ici la clé « service_role » ni un mot de passe.
// Laisser vide = mode hors ligne (données gardées dans le navigateur seulement).
window.PAIE_CONFIG = {
  supabaseUrl: '',
  supabaseAnonKey: ''
};
