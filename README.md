# Site Sandra Poli — Imóveis de alto padrão em Indaiatuba

Site estático (HTML/CSS/JS, sem funções serverless), vitrine + portfólio + painel admin.

## Estrutura

- `index.html` — vitrine pública (tour com scroll, vídeos, contadores, portfólio, popup de qualificação)
- `admin/index.html` — painel exclusivo da Sandra (`/admin/`)
- `imovel/index.html` — página individual do imóvel (`/imovel/?c=SP-001`)
- `config.js` — URL e chave pública do Supabase (placeholder até o projeto existir)
- `supabase/schema.sql` — banco, RLS e armazenamento de fotos
- `tour-scroll.mp4` — vídeo do topo (720x1280, 38,6s, GOP-6 para rolagem suave)
- `apresentacao-sandra.mp4`, `sino-celebracao.mp4`, `apresentacao-poster.jpg` — vídeos e poster

## Deploy (Vercel, plano grátis)

Projeto estático, sem funções serverless. Deploy a partir da branch `main`.
Domínio temporário da Vercel até o domínio próprio (`sandrapoli.com.br`, ainda não comprado).

## Para a Sandra cadastrar imóveis (próximo passo)

1. Criar o projeto no Supabase (plano gratuito) e rodar `supabase/schema.sql`.
2. Criar a conta administradora: **sanpoli@hotmail.com** (preferido; sanpoli75@gmail.com é reserva).
3. Registrar o e-mail dela na tabela `admins` e desligar novos cadastros.
4. Preencher `config.js` com a URL e a chave `anon` do projeto.

Sem o Supabase, a vitrine funciona e o portfólio mostra "Novas oportunidades em breve";
o painel `/admin/` mostra "Configuração pendente".
