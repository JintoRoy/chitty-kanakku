import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
const cors = {'Access-Control-Allow-Origin':'*','Access-Control-Allow-Headers':'authorization, x-client-info, apikey, content-type','Access-Control-Allow-Methods':'POST, OPTIONS'};
Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', {headers:cors});
  if (req.method !== 'POST') return new Response(JSON.stringify({error:'Method not allowed'}), {status:405,headers:{...cors,'Content-Type':'application/json'}});
  try {
    const url=Deno.env.get('SUPABASE_URL')!, anon=Deno.env.get('SUPABASE_ANON_KEY')!, service=Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const auth=req.headers.get('Authorization')||'';
    const caller=createClient(url,anon,{global:{headers:{Authorization:auth}}});
    const {data:{user},error:ue}=await caller.auth.getUser(); if(ue||!user) throw new Error('Not authenticated');
    const {data:prof,error:pe}=await caller.from('profiles').select('role').eq('user_id',user.id).single();
    if(pe||prof?.role!=='admin') throw new Error('Admin access required');
    const body=await req.json(); const name=String(body.full_name||'').trim(), email=String(body.email||'').trim().toLowerCase(), password=String(body.password||'');
    const target=body.savings_target===null||body.savings_target===''?null:Number(body.savings_target);
    if(!name||!email||password.length<8|| (target!==null&&(!Number.isFinite(target)||target<0))) throw new Error('Name, valid email, password (8+ chars), and valid optional target are required');
    const admin=createClient(url,service);
    const {data:created,error:ce}=await admin.auth.admin.createUser({email,password,email_confirm:true}); if(ce) throw ce;
    const {data:member,error:me}=await admin.from('members').insert({full_name:name,phone:String(body.phone||''),email,savings_target:target,auth_user_id:created.user.id}).select('id').single();
    if(me){await admin.auth.admin.deleteUser(created.user.id);throw me;}
    const {error:pe2}=await admin.from('profiles').update({member_id:member.id,role:'member'}).eq('user_id',created.user.id);
    if(pe2){await admin.from('members').delete().eq('id',member.id);await admin.auth.admin.deleteUser(created.user.id);throw pe2;}
    return new Response(JSON.stringify({ok:true,member_id:member.id}),{headers:{...cors,'Content-Type':'application/json'}});
  } catch(e) { return new Response(JSON.stringify({error:e instanceof Error?e.message:'Unexpected error'}),{status:400,headers:{...cors,'Content-Type':'application/json'}}); }
});
