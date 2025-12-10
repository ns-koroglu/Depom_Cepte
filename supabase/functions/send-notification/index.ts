// Dosya Yolu: supabase/functions/send-notification/index.ts

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// --- DÜZELTİLMİŞ ANAHTAR BURADA ---
// JSON string'i düzgün bir şekilde escape edildi
const SERVICE_ACCOUNT_JSON_STRING = `{
  "type": "service_account",
  "project_id": "depom-cepte-projesi",
  "private_key_id": "ff3f220be286f7f212e4f6fd18b632c94c5f0625",
  "private_key": "-----BEGIN PRIVATE KEY-----\\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDiOntSpfGS/qfM\\nFStLKz45tbR1dA+S9zB73bTim7h0h4lTp/BxEIuUjOuri50QskHuwvGIEpfNZQcT\\nfKtUIINDf+UGfkXzfyiwWia7xU1e8IHa2pq7CjH3Fi74Fohg53k+mZPR0CuTh39S\\nuJsGAlExpeq5+RAn5SJMR4HnxoKZvnIug1GkaI4dCrH6aQ1XEFSIzngqdlcErIxU\\nDPtg87BRssklgEClK1pbaIhBolQ3aOdEX0t+56tTt9LHuPil01HqtM92Pv7yh2Qc\\nbZyNi5YWNVZunn3s7vHhUDqK8yjrRHv5tnC8mu6JtCFfiPmFJ7Oe2FblhzszkTEQ\\n8BADMgYBAgMBAAECggEAAKlnVL51Ub1BJ2WRp8AiIZAVZyYmQrZ9yh1dZ8l8OIo9\\nWn6XKcJNh9GbtN5AYN0GOIxFOzH2uk9gpGvZonIP5qG+o6fsTQ7vqW7LrM8iCU30\\n/ntj0K0+25HeJE3VXn2YcX7u6EIbU1MMcJg0PkgoDaTTGXH2XDxQckTfrYDIPzcT\\nScUu6ptEaTlNOWYJAcdm3MvDCX2OD2ohs0fJCW6yZcTEGZAogtzuU3cbg/EZVg6A\\n2pss5WVKhJTvoaiigYW4td61xA7L8v95xKhUENYVOUmN6iLqWb9bltbiVPseLmkW\\nIvjgKquw/NcQMb0/5s7YIBNVtMPd04onx1qVS+wImwKBgQD0PjZnaSrBsfZsrfDc\\nq8OBIYLkhMbkhBGKFK2nFz1CC1T+f6dXjgZHAz2XrpQi55w9IJArVO7y1ssrQUXm\\nKgw6v14j4SrzLqsM9vgsMd+fPra1iHZsHNUnAwfPb9mS1Lmd4Gg/EanPQ/6siXJe\\n9R737G+g+pfA8uNnc5IUQWvgKwKBgQDtHkbsYbkq+lpQ6qMu6g2a6xGTT22LHWUJ\\ntbW1Nz0ieBe5Ycv9wtLUDPBXM9Igz9BBkFbvU4UwT7cWGtwVWFo1wwPTjerFqac8\\nZMMhFNRY5r9k0Uir1hlXwkZR6cGh73UrvfJD5rDxsUaSFCBuarb2B0LxWBNpawk9\\nP/BHM4LwgwKBgQDe1wwoGYnLI6WjzqedjpFXdc3I1WPqBp1CEE/Hzao0YcZwVOPH\\nPGt5yvkdNUku94ZTNyySfHFu2o6ProQp1V9HEma/8aaQLZoewA35tJ9E2aE1y4XQ\\nahYH+/naR0CJeNDJvH8gW+tEkdMAdH8HKDnTFcNbaoeeoXzdXFKBbJcR9QKBgQCn\\nNpq9R4zVCgd22ICLLPK7NNoIEBMn72q5FjM1v+aU0Cuqx5SbNzCF6TnzxM+B5Arw\\nsWEdFMDv+MccB4T8aHn1P7kLDyFokuMka8pPIek9aDvAVPXyd+EXSiFc0oOCNuNi\\nHWkjCSPuzRz/FsJoG0k65pQGrh3CUYEKeHRxQZotEQKBgHFvpYee5wJY7ImViNW1\\nflzdxpyNnNljYflDDj3BD7j60yAnyynNrZ1YI2TgUqss397ymK5AnReBqMxJKBMS\\nnbwwezc+g0ZaulMy3FMfqqzwWvFCsKdb9k6w3VdCd0zFyRzKzXRoOUeTkrTSDqZF\\nP9K2vPR+SHBlRbjnCpUaQOuP\\n-----END PRIVATE KEY-----\\n",
  "client_email": "supabase-fcm-sender@depom-cepte-projesi.iam.gserviceaccount.com",
  "client_id": "115764642723492151444",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/supabase-fcm-sender%40depom-cepte-projesi.iam.gserviceaccount.com",
  "universe_domain": "googleapis.com"
}`;
// --- ANAHTAR DEĞİŞİKLİĞİ SONU ---

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
      { auth: { autoRefreshToken: false, persistSession: false } }
    );

    const body = await req.json();
    const { title, body: notificationBody, type = 'general', target_role, data } = body;

    if (!title || !notificationBody) {
      return new Response(JSON.stringify({ error: 'Title and body are required' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: notification, error: insertError } = await supabaseClient
      .from('notifications')
      .insert({
        title,
        body: notificationBody,
        type,
        target_role: target_role || null,
        data: data || {},
        product_id: data?.product_id || null,
      })
      .select()
      .single();

    if (insertError) {
      console.error('DB Insert Error:', insertError);
      return new Response(JSON.stringify({ error: 'Failed to create notification' }), {
        status: 400,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    console.log('Notification added successfully:', notification);

    let targetUserIds: string[] = [];
    if (target_role) {
      const roles = Array.isArray(target_role) ? target_role : [target_role];
      const { data: roleUsers } = await supabaseClient
        .from('users')
        .select('uid') 
        .in('role', roles);
      targetUserIds = roleUsers?.map((u: any) => u.uid) || [];
      
      if (targetUserIds.length > 0) {
        console.log(`Sending to ${targetUserIds.length} users for roles: ${roles.join(', ')}`);
      } else {
        console.log(`No users found for roles: ${roles.join(', ')}`);
      }
    } else {
      switch (type) {
        case 'requisition':
          const { data: adminUsers } = await supabaseClient
            .from('users')
            .select('uid')
            .in('role', ['admin', 'manager', 'depo']);
          targetUserIds = adminUsers?.map((u: any) => u.uid) || [];
          console.log('Broadcasting requisition to', targetUserIds.length, 'admin/manager/depo users');
          break;
        case 'general':
          const { data: allUsers } = await supabaseClient.from('users').select('uid');
          targetUserIds = allUsers?.map((u: any) => u.uid) || [];
          console.log('Broadcasting general to all', targetUserIds.length, 'users');
          break;
        default:
          console.log('Skipping push: Unknown type and no target_role');
          targetUserIds = [];
      }
    }

    if (targetUserIds.length > 0) {
      await sendFCMPush(supabaseClient, targetUserIds, { title, body: notificationBody, data });
    } else {
      console.log('Skipping push: No target users found');
    }

    return new Response(JSON.stringify({ 
      message: 'Notification created successfully', 
      notification_id: notification.id 
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });

  } catch (error) {
    console.error('Function Error:', error);
    return new Response(JSON.stringify({ error: `Internal server error: ${error.message}` }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});

async function sendFCMPush(supabaseClient: any, userIds: string[], notificationData: any) {
  const { data: devices } = await supabaseClient
    .from('user_devices')
    .select('fcm_token')
    .in('user_id', userIds);

  const deviceTokens = devices?.map((d: any) => d.fcm_token).filter(Boolean) || [];
  if (deviceTokens.length === 0) {
    console.log(`No device tokens found for ${userIds.length} users.`);
    return;
  }

  console.log(`Found ${deviceTokens.length} tokens for ${userIds.length} users`);
  
  let serviceAccount: any;
  try {
    serviceAccount = JSON.parse(SERVICE_ACCOUNT_JSON_STRING);
    serviceAccount.private_key = serviceAccount.private_key.replace(/\\n/g, '\n');
  } catch (e) {
    console.error('Failed to parse SERVICE_ACCOUNT_JSON_STRING as JSON:', e);
    return;
  }

  const accessToken = await getFCMAccessToken(serviceAccount);
  if (!accessToken) {
    console.error('Failed to get FCM access token');
    return;
  }
  
  // Data objesini string değerlere çevir
  const fcmData: { [key: string]: string } = {};
  if (notificationData.data) {
    Object.keys(notificationData.data).forEach(key => {
      fcmData[key] = String(notificationData.data[key]);
    });
  }

  // TEK TEK GÖNDERİM - en güvenli yöntem
  for (const token of deviceTokens) {
    const message = {
      message: {
        token: token, // Tek token kullanıyoruz
        notification: {
          title: notificationData.title,
          body: notificationData.body
        },
        data: fcmData,
        apns: {
          payload: {
            aps: {
              sound: 'default',
              badge: 1
            }
          }
        },
        android: {
          priority: 'high',
          notification: {
            sound: 'default',
            channel_id: 'default'
          }
        }
      }
    };

    try {
      const response = await fetch(`https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${accessToken}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(message),
      });

      if (response.ok) {
        console.log(`FCM Sent successfully to token: ${token.substring(0, 10)}...`);
      } else {
        const errorData = await response.json();
        console.error('FCM Error for token:', token.substring(0, 10) + '...', errorData);
      }
    } catch (fcmError) {
      console.error('FCM Send Error for token:', token.substring(0, 10) + '...', fcmError);
    }
    
    // Küçük bir bekleme süresi ekleyelim (isteğe bağlı)
    await new Promise(resolve => setTimeout(resolve, 10));
  }
}

async function getFCMAccessToken(serviceAccount: any): Promise<string | null> {
  const { private_key, client_email } = serviceAccount;
  if (!private_key || !client_email) {
    console.error('Invalid service account: missing private_key or client_email');
    return null;
  }
  const now = Math.floor(Date.now() / 1000);
  const exp = now + 3600;
  const header = { alg: 'RS256', typ: 'JWT' };
  const encodedHeader = btoa(JSON.stringify(header)).replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
  const payload = {
    iss: client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    exp,
    iat: now,
  };
  const encodedPayload = btoa(JSON.stringify(payload)).replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
  const jwt = `${encodedHeader}.${encodedPayload}`;
  const signature = await signJWT(jwt, private_key);
  if (!signature) return null;
  const signedJwt = `${jwt}.${signature}`;
  const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: signedJwt,
    }),
  });
  if (tokenResponse.ok) {
    const tokenData = await tokenResponse.json();
    console.log('FCM Access Token Generated Successfully');
    return tokenData.access_token;
  } else {
    console.error('Token Exchange Error:', await tokenResponse.text());
    return null;
  }
}

async function signJWT(jwt: string, privateKeyPem: string): Promise<string | null> {
  const pemHeader = '-----BEGIN PRIVATE KEY-----';
  const pemFooter = '-----END PRIVATE KEY-----';
  let pemContent = privateKeyPem
    .replace(pemHeader, '')
    .replace(pemFooter, '')
    .replace(/\s+/g, '');
  try {
    const keyData = Uint8Array.from(atob(pemContent), c => c.charCodeAt(0));
    const privateKey = await crypto.subtle.importKey(
      'pkcs8',
      keyData,
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      true,
      ['sign']
    );
    const encodedData = new TextEncoder().encode(jwt);
    const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', privateKey, encodedData);
    return btoa(String.fromCharCode(...new Uint8Array(signature)))
      .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
  } catch (signError) {
    console.error('JWT Signing Error:', signError);
    return null;
  }
}