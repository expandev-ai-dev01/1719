# LoveCakes - Frontend

Interface de compra e venda de bolos artesanais.

## Tecnologias

- React 18.3.1
- TypeScript 5.6.3
- Vite 5.4.11
- TailwindCSS 3.4.14
- React Router DOM 6.26.2
- TanStack Query 5.59.20
- Axios 1.7.7
- Zustand 5.0.1

## Estrutura do Projeto

```
src/
├── app/                 # Configuração da aplicação
│   ├── App.tsx         # Componente raiz
│   ├── providers.tsx   # Provedores de contexto
│   └── router.tsx      # Configuração de rotas
├── assets/             # Recursos estáticos
│   └── styles/         # Estilos globais
├── core/               # Componentes e utilitários compartilhados
│   ├── components/     # Componentes genéricos
│   ├── lib/           # Configurações de bibliotecas
│   └── utils/         # Funções utilitárias
├── domain/            # Módulos de domínio
└── pages/             # Páginas da aplicação
    └── layouts/       # Layouts compartilhados
```

## Comandos

```bash
# Instalar dependências
npm install

# Desenvolvimento
npm run dev

# Build para produção
npm run build

# Preview da build
npm run preview

# Lint
npm run lint
```

## Variáveis de Ambiente

Crie um arquivo `.env` baseado no `.env.example`:

```
VITE_API_URL=http://localhost:3000
VITE_API_VERSION=v1
VITE_API_TIMEOUT=30000
```

## Funcionalidades

- [x] Estrutura base da aplicação
- [x] Configuração de rotas
- [x] Layout principal
- [ ] Catálogo de produtos
- [ ] Detalhes do produto
- [ ] Sistema de pedidos

## Padrões de Código

- Componentes funcionais com TypeScript
- Hooks personalizados para lógica reutilizável
- TanStack Query para gerenciamento de estado do servidor
- Tailwind CSS para estilização
- Estrutura modular por domínio