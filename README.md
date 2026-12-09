# NORTE SOLAR — aplicativos Android

Dois APKs independentes: **NORTE SOLAR ADM** e **NORTE SOLAR Cliente**. Ambos usam o mesmo projeto Supabase e políticas RLS.

## O que já está incluído
- Login por e-mail e senha; não existe cadastro público.
- Aplicativo ADM separado, com gestão de parâmetros, cadastro de concessionárias por município e criação de usuários clientes por Edge Function.
- Aplicativo Cliente com consumo mensal em kWh, seleção de UF e município via API oficial do IBGE.
- Irradiação climatológica por coordenadas via NASA POWER, obtidas por geocodificação Open-Meteo.
- Cálculo por média anual e por menor média mensal; módulo selecionável; PR configurável.
- Workflow GitHub Actions para gerar os dois APKs.

## Configuração obrigatória do Supabase
1. Crie um projeto Supabase.
2. Execute `supabase/migrations/202612090001_norte_solar.sql` no SQL Editor.
3. Publique a função `create-client-user` com `supabase functions deploy create-client-user`.
4. Configure os secrets da função: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`. A chave service role fica somente no servidor; nunca no APK.
5. Crie o primeiro usuário administrador no Supabase Auth Dashboard e promova o perfil pelo SQL:
   `update public.profiles set role='admin' where id=(select id from auth.users where email='SEU_EMAIL');`
6. No GitHub, cadastre Actions Variables `VITE_SUPABASE_URL` e `VITE_SUPABASE_ANON_KEY`. A chave anon/public pode estar no cliente; a service role não.
7. Execute Actions → Build NORTE SOLAR APKs. Baixe os dois artefatos.

## Dados solares e concessionárias
Os municípios são carregados do IBGE. A irradiação é uma climatologia NASA POWER para as coordenadas retornadas pelo serviço Open-Meteo; valores são estimativas e devem ser conferidos no estudo do local. A tabela concessionaires deve ser preenchida com a base oficial de distribuição (ANEEL) ou pelo administrador. O aplicativo não inventa uma concessionária quando não há registro: mostra “Não cadastrada”.

## Cálculo
`N = ceil(consumo_mensal / (HSP × 30 × PR × potência_módulo_kW))`.
O dimensionamento principal usa a menor média mensal climatológica para evitar apresentar a média anual como garantia de atendimento em todos os meses. Sempre verificar telhado, orientação, inclinação, sombreamento, tensão/corrente do inversor, regras de compensação e consumo mínimo.
