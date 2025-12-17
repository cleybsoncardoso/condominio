# Exemplo de Workflow Prático

Este documento mostra exemplos práticos de como usar os scripts e configurações para trabalhar entre as duas empresas.

## 📅 Dia a Dia

### Cenário 1: Trabalhando na Empresa 1 pela Manhã

```bash
# 1. Trocar para configuração da Empresa 1
./scripts/switch-company.sh empresa1

# 2. Trabalhar normalmente
git checkout -b feature/nova-funcionalidade
# ... fazer alterações ...
git add .
git commit -m "feat: adiciona nova funcionalidade"

# 3. Push para Bitbucket
git push bitbucket feature/nova-funcionalidade

# 4. Criar PR no Bitbucket (via interface web)
```

### Cenário 2: Trabalhando na Empresa 2 à Tarde

```bash
# 1. Trocar para configuração da Empresa 2
./scripts/switch-company.sh empresa2

# 2. Trabalhar normalmente
git checkout -b fix/correcao-bug
# ... fazer alterações ...
git add .
git commit -m "fix: corrige bug crítico"

# 3. Push para GitHub
git push github fix/correcao-bug

# 4. Criar PR no GitHub (via interface web)
```

---

## 🔄 Sincronização de Código

### Quando você precisa compartilhar código entre empresas

```bash
# 1. Certifique-se de estar na branch correta
git checkout main

# 2. Sincronizar de Bitbucket para GitHub
./scripts/sync-repos.sh bitbucket-to-github

# Ou vice-versa
./scripts/sync-repos.sh github-to-bitbucket

# Ou sincronizar ambos os lados
./scripts/sync-repos.sh both
```

**⚠️ Atenção:** Resolva conflitos manualmente se necessário.

---

## 🚀 Deploy

### Deploy para Empresa 1 (GCP)

```bash
# 1. Trocar para Empresa 1
./scripts/switch-company.sh empresa1

# 2. Fazer deploy
./scripts/deploy.sh empresa1
```

### Deploy para Empresa 2 (AWS)

```bash
# 1. Trocar para Empresa 2
./scripts/switch-company.sh empresa2

# 2. Fazer deploy
./scripts/deploy.sh empresa2
```

---

## 🔐 Configuração Inicial (Uma Vez)

### Passo 1: Gerar SSH Keys

```bash
./scripts/setup-ssh-keys.sh
```

Isso irá:
- Gerar duas chaves SSH separadas
- Configurar `~/.ssh/config`
- Mostrar as chaves públicas para você adicionar no Bitbucket e GitHub

### Passo 2: Configurar Remotes Git

```bash
./scripts/setup-git-remotes.sh
```

Quando solicitado, informe:
- URL do repositório Bitbucket (ex: `git@bitbucket-empresa1:empresa/repo.git`)
- URL do repositório GitHub (ex: `git@github-empresa2:empresa/repo.git`)

### Passo 3: Configurar Variáveis de Ambiente

```bash
# Copiar templates
cp .env.example .env.empresa1
cp .env.example .env.empresa2

# Editar com suas configurações
nano .env.empresa1  # Preencher com dados da Empresa 1
nano .env.empresa2  # Preencher com dados da Empresa 2
```

### Passo 4: Configurar Git User (Opcional)

Se você quiser configurar emails diferentes por padrão:

```bash
export GIT_EMAIL_EMP1="seu.email@empresa1.com"
export GIT_NAME_EMP1="Seu Nome - Empresa 1"
export GIT_EMAIL_EMP2="seu.email@empresa2.com"
export GIT_NAME_EMP2="Seu Nome - Empresa 2"
```

Adicione essas linhas ao seu `~/.bashrc` ou `~/.zshrc` para persistir.

---

## 💡 Dicas de Produtividade

### Aliases Git Úteis

Adicione ao seu `~/.gitconfig`:

```ini
[alias]
    # Ver status de ambos os remotes
    status-all = "!git fetch --all && git status"
    
    # Push para ambos
    push-all = "!git push bitbucket && git push github"
    
    # Ver diferenças entre remotes
    diff-remotes = "!git diff bitbucket/main github/main"
```

### Usando direnv para Auto-Configuração

Instale `direnv` e crie um arquivo `.envrc` na raiz do projeto:

```bash
# .envrc
if [ -f ".env.empresa1" ] && git config user.email | grep -q "empresa1"; then
    dotenv .env.empresa1
elif [ -f ".env.empresa2" ] && git config user.email | grep -q "empresa2"; then
    dotenv .env.empresa2
fi
```

Isso carregará automaticamente as variáveis de ambiente quando você entrar no diretório.

### Script de Inicialização Diária

Crie um script `start-work.sh`:

```bash
#!/bin/bash
# start-work.sh - Inicializa ambiente de trabalho

COMPANY=$1

if [ -z "$COMPANY" ]; then
    echo "Uso: ./start-work.sh [empresa1|empresa2]"
    exit 1
fi

./scripts/switch-company.sh $COMPANY

# Abrir editor/IDE
code .  # ou seu editor preferido

echo "✅ Ambiente configurado para $COMPANY"
```

---

## 🐛 Troubleshooting

### Problema: "Permission denied (publickey)" ao fazer push

**Solução:**
```bash
# Verificar se a chave SSH está sendo usada
ssh -T git@bitbucket-empresa1
ssh -T git@github-empresa2

# Se falhar, verificar configuração SSH
cat ~/.ssh/config
```

### Problema: Git usando email/usuário errado

**Solução:**
```bash
# Verificar configuração atual
git config user.email
git config user.name

# Trocar de empresa novamente
./scripts/switch-company.sh empresa1  # ou empresa2
```

### Problema: Conflitos ao sincronizar

**Solução:**
```bash
# Ver diferenças antes de sincronizar
git fetch --all
git diff bitbucket/main github/main

# Resolver conflitos manualmente
git checkout main
git merge bitbucket/main  # ou github/main
# Resolver conflitos...
git push bitbucket main
git push github main
```

---

## 📊 Checklist Semanal

- [ ] Verificar se ambas as branches principais estão sincronizadas
- [ ] Revisar configurações de ambiente
- [ ] Atualizar dependências se necessário
- [ ] Verificar se os scripts ainda funcionam após atualizações do sistema

---

**Última atualização:** $(date)
