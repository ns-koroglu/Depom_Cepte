// Dosya Yolu: supabase/functions/create-new-user/index.ts

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

console.log("Create New User Function V3 (With Personal Warehouse)");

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

  // CORS headers ekleyelim
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS'
  };

  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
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

    // JSON body'yi güvenli şekilde parse et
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

    const { email, password, name, role, branchId } = body;

    if (!email || !password || !name || !role || !branchId) {
      return new Response(JSON.stringify({ 
        error: 'Gerekli bilgiler eksik.',
        required: ['email', 'password', 'name', 'role', 'branchId']
      }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log('Yeni kullanıcı oluşturuluyor:', { email, name, role, branchId });

    // 1. Ana şubenin bilgilerini al (yeni depo için template)
    const { data: mainBranch, error: branchError } = await supabaseAdmin
      .from('warehouses')
      .select('*')
      .eq('id', branchId)
      .single();

    if (branchError || !mainBranch) {
      console.error('Ana şube bulunamadı:', branchError);
      return new Response(JSON.stringify({ error: 'Ana şube bulunamadı' }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 2. Kullanıcıyı oluştur
    const { data: authData, error: authError } = await supabaseAdmin.auth.admin.createUser({
      email,
      password,
      email_confirm: true, // Doğrudan onayla
      user_metadata: {
        name,
        role,
        must_change_password: true,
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
    if (!newUser) throw new Error('Kullanıcı oluşturulamadı.');
    
    console.log('Auth kullanıcısı oluşturuldu:', newUser.id);

    // 3. Yeni kullanıcı için BOŞ bir depo oluştur
    const { data: newWarehouse, error: warehouseError } = await supabaseAdmin
      .from('warehouses')
      .insert({
        name: `${name} - Depo`,
        phone: mainBranch.phone || '',
        address: mainBranch.address ? `${mainBranch.address} - ${name} Şubesi` : `${name} Şubesi`,
        parent_branch_id: branchId, // Ana şubeye bağlı
        created_by: newUser.id,
      })
      .select()
      .single();

    if (warehouseError) {
      console.error('Yeni depo oluşturma hatası:', warehouseError);
      await supabaseAdmin.auth.admin.deleteUser(newUser.id);
      return new Response(JSON.stringify({ error: warehouseError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log('Yeni depo oluşturuldu:', newWarehouse.id);

    // 4. Kullanıcı bilgilerini public.users tablosuna ekle (YENI DEPO ID'si ile)
    const { data: userData, error: userError } = await supabaseAdmin
      .from('users')
      .insert({
        uid: newUser.id,
        email: newUser.email,
        name,
        role,
        branch_id: newWarehouse.id, // ✅ Yeni oluşturulan depo ID'si
        must_change_password: true,
      })
      .select()
      .single();

    if (userError) {
      console.error('Kullanıcı verisi oluşturma hatası:', userError);
      await supabaseAdmin.auth.admin.deleteUser(newUser.id);
      await supabaseAdmin.from('warehouses').delete().eq('id', newWarehouse.id);
      return new Response(JSON.stringify({ error: userError.message }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    console.log('Kullanıcı verisi oluşturuldu:', userData.uid);

    console.log('Yeni kullanıcı ve kişisel depo başarıyla oluşturuldu:', {
      user_id: newUser.id,
      warehouse_id: newWarehouse.id,
      user_email: newUser.email
    });

    return new Response(JSON.stringify({
      message: 'Kullanıcı başarıyla eklendi ve kişisel deposu oluşturuldu!',
      user_id: newUser.id,
      warehouse_id: newWarehouse.id,
      email: newUser.email,
      name: name,
      role: role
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