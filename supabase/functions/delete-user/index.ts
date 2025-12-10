import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

console.log("Delete User Function Initialized");

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS'
};

serve(async (req) => {
  // CORS preflight isteği
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
        },
      }
    );

    const token = req.headers.get('Authorization')?.replace('Bearer ', '');
    if (!token) {
      return new Response(JSON.stringify({ error: 'Yetkilendirme tokeni eksik.' }), { 
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: userDataFromToken, error: tokenError } = await supabaseAdmin.auth.getUser(token);
    if (tokenError) {
      return new Response(JSON.stringify({ error: 'Geçersiz yetkilendirme tokeni.' }), { 
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Fonksiyonu çağıran kullanıcının rolünü kontrol et
    const { data: callingUser, error: roleError } = await supabaseAdmin
      .from('users')
      .select('role')
      .eq('uid', userDataFromToken.user.id)
      .single();

    if (roleError || callingUser.role !== 'admin') {
      return new Response(JSON.stringify({ error: 'Bu işlemi yapmak için yönetici yetkiniz yok.' }), { 
        status: 403,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { userIdToDelete } = await req.json();

    if (!userIdToDelete) {
      return new Response(JSON.stringify({ error: 'Silinecek kullanıcı ID\'si eksik.' }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 1. Önce public.users tablosundaki kaydı sil
    const { error: userTableError } = await supabaseAdmin
      .from('users')
      .delete()
      .eq('uid', userIdToDelete);

    if (userTableError) {
      console.error('Kullanıcı verisi silme hatası:', userTableError);
      return new Response(JSON.stringify({ error: userTableError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 2. Sonra Supabase Auth içindeki kullanıcıyı sil
    const { error: authDeleteError } = await supabaseAdmin.auth.admin.deleteUser(userIdToDelete);

    if (authDeleteError) {
      console.error('Auth kullanıcı silme hatası:', authDeleteError);
      return new Response(JSON.stringify({ error: authDeleteError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log('Kullanıcı başarıyla silindi:', userIdToDelete);

    return new Response(JSON.stringify({
      message: 'Kullanıcı başarıyla silindi!',
    }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });

  } catch (e) {
    console.error('Function error:', e.message);
    return new Response(JSON.stringify({ error: e.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});