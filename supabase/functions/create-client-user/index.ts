import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
Deno.serve(async (req) => {
 if (req.method !== 'POST') return new Response('Method not allowed',{status:405});
 const auth = req.headers.get('Authorization') || '';
 const url = Deno.env.get('SUPABASE_URL')!;
 const anon = Deno.env.get('SUPABASE_ANON_KEY')!;
 const service = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
 const caller = createClient(url,anon,{global:{headers:{Authorization:auth}}});
 const {data:{user},error:authError}=await caller.auth.getUser();
 if(authError||!user) return Response.json({error:'Não autenticado'},{status:401});
 const admin = createClient(url,service);
 const {data:profile}=await admin.from('profiles').select('role,active').eq('id',user.id).single();
 if(profile?.role!=='admin'||!profile.active) return Response.json({error:'Somente administrador pode criar acessos.'},{status:403});
 const {email,password,full_name}=await req.json();
 if(!email||!password||password.length<8||!full_name) return Response.json({error:'Informe nome, e-mail e senha com pelo menos 8 caracteres.'},{status:400});
 const {data,error}=await admin.auth.admin.createUser({email,password,email_confirm:true,user_metadata:{full_name}});
 if(error) return Response.json({error:error.message},{status:400});
 return Response.json({message:'Usuário criado com sucesso.',user_id:data.user.id});
});
