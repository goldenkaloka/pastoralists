import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://yxvjxgbdoixjwdfmvuwf.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inl4dmp4Z2Jkb2l4andkZm12dXdmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIzMDY4MjYsImV4cCI6MjA4Nzg4MjgyNn0.01VQ_TL-UcyeHkxR64t4xDVbt_-y0VMYS5xVyOzEvt0';

SupabaseClient get supabase => Supabase.instance.client;
