# Site Sandra Poli | Guia de implantação (Supabase)

## O que há nesta pasta
| Arquivo | Função |
|---|---|
| `index.html` | Site público (vitrine e portfólio completo lidos do banco) |
| `tour-scroll.mp4` | Vídeo do topo (deve ficar ao lado do `index.html`) |
| `imovel/index.html` | Página individual de cada imóvel: `seusite.com.br/imovel/?c=SP-001` |
| `admin/index.html` | Painel exclusivo da Sandra: `seusite.com.br/admin/` |
| `config.js` | Endereço e chave pública do seu projeto Supabase |
| `supabase/schema.sql` | Cria o banco, as regras de segurança e o armazenamento das fotos |

## Passo a passo
1. Crie uma conta e um projeto em https://supabase.com (plano gratuito atende).
2. Em **SQL Editor > New query**, cole o conteúdo de `supabase/schema.sql` e clique em **Run**. O banco começa vazio.
3. Em **Authentication > Users > Add user**, crie o usuário da Sandra (e-mail e senha forte) marcando "Auto Confirm User".
4. Volte ao SQL Editor e rode a última instrução do arquivo (a que está comentada), trocando pelo e-mail dela. Isso a registra como única administradora.
5. Em **Authentication > Sign In / Providers**, desligue **"Allow new users to sign up"**. Assim ninguém mais consegue criar conta.
6. Em **Project Settings > API**, copie **Project URL** e **anon public key** e cole em `config.js`.
7. Em **Authentication > URL Configuration**, informe o endereço do site (necessário para o link "Esqueci minha senha").
8. Envie TODA a pasta para a hospedagem (mantendo as subpastas `admin/` e `imovel/`).
9. Abra `seusite.com.br/admin/`, entre com a conta da Sandra e cadastre o primeiro imóvel.

## Como a segurança funciona
- A chave `anon` no `config.js` é pública de propósito. Quem protege os dados são as regras RLS do `schema.sql`:
  o público só **lê** imóveis não vendidos; **inserir, editar e excluir** (imóveis e fotos) só é aceito para o usuário listado na tabela `admins`.
- Mesmo que alguém abra `/admin/` ou crie uma conta, o banco recusa qualquer escrita.
- Nunca coloque a chave `service_role` em nenhum arquivo do site.

## Limites e observações
- A prévia de link (imagem e título) ao colar `/imovel/?c=SP-001` no WhatsApp exige renderização no servidor (ex.: uma Edge Function do Supabase ou Netlify/Vercel). Sem isso, o link abre normalmente, mas sem o cartão de prévia.
- O vídeo do topo (`tour-scroll.mp4`, ~23 MB) deve estar na mesma pasta do `index.html`.
- A biblioteca `supabase-js` é carregada da CDN jsDelivr (versão fixa 2.45.4).
