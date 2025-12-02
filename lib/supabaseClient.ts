import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL as string;
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY as string;

// Crea un cliente de Supabase para ser usado en el frontend
export const supabase = createClient(supabaseUrl, supabaseAnonKey);
