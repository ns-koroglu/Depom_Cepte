// Dosya Yolu: supabase/functions/create-business-and-admin/index.ts

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

console.log("Create Business and Admin Function V4 (Optimized)");

serve(async (req) => {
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

  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS'
  };

  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    let body;
    try {
      const text = await req.text();
      body = text ? JSON.parse(text) : {};
    } catch (parseError) {
      console.error('JSON parsing error:', parseError);
      return new Response(JSON.stringify({ error: 'Geçersiz JSON formatı' }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { branchName, contactPhone, address, adminEmail, adminPassword, contactName } = body;

    if (!branchName || !adminEmail || !adminPassword || !contactName) {
      return new Response(JSON.stringify({ 
        error: 'Gerekli bilgiler eksik.',
        required: ['branchName', 'adminEmail', 'adminPassword', 'contactName'],
        received: { branchName, adminEmail, contactName }
      }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log('İşlem başlıyor:', { branchName, adminEmail, contactName });

    // 1. Admin kullanıcısını oluştur (tek seferde onaylı)
    const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
      email: adminEmail,
      password: adminPassword,
      email_confirm: true, // Doğrudan onayla
      user_metadata: {
        name: contactName,
        role: 'admin',
        must_change_password: false,
      },
    });

    if (authError) {
      console.error('Auth kullanıcı oluşturma hatası:', authError);
      return new Response(JSON.stringify({ error: authError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const newUser = authData.user;
    if (!newUser) {
      throw new Error('Kullanıcı oluşturulamadı.');
    }

    console.log('Auth kullanıcısı oluşturuldu:', newUser.id);

    // 2. Yeni warehouse oluştur (OTONOM ID ile)
    const { data: branchData, error: branchError } = await supabaseAdmin
      .from('warehouses')
      .insert({
        name: branchName,
        phone: contactPhone || '',
        address: address || '',
        created_by: newUser.id,
        // id: newUser.id // ❌ BU SATIRI KALDIRIN - Otomatik UUID oluştursun
      })
      .select()
      .single();

    if (branchError) {
      console.error('Warehouse oluşturma hatası:', branchError);
      await supabaseAdmin.auth.admin.deleteUser(newUser.id);
      return new Response(JSON.stringify({ error: branchError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" }, // DÜZELTİLDİ: virgül yerine noktalı virgül
      });
    }

    console.log('Warehouse oluşturuldu:', branchData.id);

    // 3. Kullanıcı bilgilerini ekle
    const { data: userData, error: userError } = await supabaseAdmin
      .from('users')
      .insert({
        uid: newUser.id,
        email: newUser.email,
        name: contactName,
        role: 'admin',
        branch_id: branchData.id, // ✅ Yeni warehouse ID'si
        must_change_password: false,
      })
      .select()
      .single();

    if (userError) {
      console.error('Kullanıcı verisi oluşturma hatası:', userError);
      await supabaseAdmin.auth.admin.deleteUser(newUser.id);
      await supabaseAdmin.from('warehouses').delete().eq('id', branchData.id);
      return new Response(JSON.stringify({ error: userError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log('Kullanıcı verisi oluşturuldu:', userData.uid);

    console.log('✅ Yeni işletme ve admin başarıyla oluşturuldu:', {
      user_id: newUser.id,
      warehouse_id: branchData.id,
      warehouse_name: branchName
    });

    return new Response(JSON.stringify({
      message: 'Kayıt başarılı!',
      user_id: newUser.id,
      branch_id: branchData.id,
      email: newUser.email,
      name: contactName,
      warehouse_name: branchName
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