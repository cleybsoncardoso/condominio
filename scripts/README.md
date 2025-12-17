# Scripts de Automação Multi-Stack

Este diretório contém scripts úteis para trabalhar entre diferentes stacks de empresas.

## 📋 Scripts Disponíveis

### 1. `setup-git-remotes.sh`
Configura múltiplos remotes Git (Bitbucket e GitHub).

**Uso:**
```bash
chmod +x scripts/setup-git-remotes.sh
./scripts/setup-git-remotes.sh
```

### 2. `switch-company.sh`
Alterna entre configurações das empresas (Git, variáveis de ambiente, etc.).

**Uso:**
```bash
chmod +x scripts/switch-company.sh
./scripts/switch-company.sh empresa1  # ou empresa2
```

**Variáveis de ambiente opcionais:**
```bash
export GIT_EMAIL_EMP1="seu.email@empresa1.com"
export GIT_NAME_EMP1="Seu Nome - Empresa 1"
export GIT_EMAIL_EMP2="seu.email@empresa2.com"
export GIT_NAME_EMP2="Seu Nome - Empresa 2"
```

### 3. `sync-repos.sh`
Sincroniza código entre Bitbucket e GitHub.

**Uso:**
```bash
chmod +x scripts/sync-repos.sh
./scripts/sync-repos.sh both              # Sincroniza ambos os lados
./scripts/sync-repos.sh bitbucket-to-github  # Só Bitbucket → GitHub
./scripts/sync-repos.sh github-to-bitbucket  # Só GitHub → Bitbucket
```

**Pré-requisitos:**
- Remotes configurados (use `setup-git-remotes.sh`)
- Branch principal chamada `main` (ou ajuste a variável `MAIN_BRANCH` no script)

### 4. `deploy.sh`
Faz deploy para GCP ou AWS baseado no ambiente configurado.

**Uso:**
```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh empresa1  # Deploy para GCP
./scripts/deploy.sh empresa2  # Deploy para AWS
```

**Nota:** Você precisará ajustar os comandos de build e deploy dentro do script conforme seu projeto específico.

## 🔧 Configuração Inicial

1. **Configure os arquivos de ambiente:**
   ```bash
   cp .env.example .env.empresa1
   cp .env.example .env.empresa2
   # Edite os arquivos com suas configurações
   ```

2. **Configure os remotes Git:**
   ```bash
   ./scripts/setup-git-remotes.sh
   ```

3. **Teste a troca de empresa:**
   ```bash
   ./scripts/switch-company.sh empresa1
   git config user.email  # Verificar se mudou
   ```

## 💡 Dicas

- Use aliases Git para facilitar (veja `IDEIAS_INTEGRACAO_STACKS.md`)
- Configure SSH keys diferentes para cada empresa
- Use `direnv` para carregar automaticamente variáveis de ambiente por diretório

## 🚀 Próximos Passos

Consulte `IDEIAS_INTEGRACAO_STACKS.md` para mais ideias de integração e automação.
