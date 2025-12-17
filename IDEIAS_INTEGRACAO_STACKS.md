# Guia de Integração entre Stacks Multi-Empresa

Este documento contém ideias práticas para trabalhar eficientemente entre duas empresas com stacks diferentes:

## 📋 Stacks Identificadas

### Empresa 1 (Stack Google/Microsoft)
- **Repositório**: Bitbucket
- **Comunicação**: Slack
- **Cloud**: GCP (Google Cloud Platform)

### Empresa 2 (Stack Microsoft/AWS)
- **Repositório**: GitHub
- **Comunicação**: Microsoft Teams
- **Cloud**: AWS
- **DevOps**: Azure DevOps

---

## 🚀 Ideias de Integração e Automação

### 1. **Sincronização de Repositórios**

#### Script de Sincronização Git (Bitbucket ↔ GitHub)
Crie um script que sincroniza branches entre os dois repositórios:

```bash
#!/bin/bash
# sync-repos.sh - Sincroniza código entre Bitbucket e GitHub

# Configurar remotes
git remote add bitbucket https://bitbucket.org/empresa1/repo.git
git remote add github https://github.com/empresa2/repo.git

# Sincronizar de Bitbucket para GitHub
git fetch bitbucket
git checkout main
git merge bitbucket/main
git push github main

# Ou vice-versa
git fetch github
git merge github/main
git push bitbucket main
```

**Uso prático**: Útil quando você precisa compartilhar código ou manter versões sincronizadas.

---

### 2. **Configuração Multi-Ambiente com Variáveis**

#### Arquivo `.env` por Empresa
Crie arquivos de configuração separados:

```bash
# .env.empresa1
REPO_TYPE=bitbucket
CLOUD_PROVIDER=gcp
CHAT_PLATFORM=slack
SLACK_WEBHOOK=https://hooks.slack.com/...

# .env.empresa2
REPO_TYPE=github
CLOUD_PROVIDER=aws
CHAT_PLATFORM=teams
TEAMS_WEBHOOK=https://outlook.office.com/webhook/...
```

#### Script de Troca de Ambiente
```bash
#!/bin/bash
# switch-company.sh - Alterna entre configurações das empresas

if [ "$1" == "empresa1" ]; then
    cp .env.empresa1 .env
    git config user.email "seu.email@empresa1.com"
    git config user.name "Seu Nome - Empresa 1"
    echo "✅ Configurado para Empresa 1 (Bitbucket/GCP/Slack)"
elif [ "$1" == "empresa2" ]; then
    cp .env.empresa2 .env
    git config user.email "seu.email@empresa2.com"
    git config user.name "Seu Nome - Empresa 2"
    echo "✅ Configurado para Empresa 2 (GitHub/AWS/Teams)"
fi
```

---

### 3. **Notificações Cross-Platform**

#### Integração Slack ↔ Teams
Crie um webhook bridge para receber notificações de ambas as plataformas:

**Caso de uso**: Quando um PR é aberto no GitHub (Empresa 2), notificar no Slack (Empresa 1) e vice-versa.

```javascript
// webhook-bridge.js
const express = require('express');
const axios = require('axios');

const app = express();
app.use(express.json());

// GitHub → Slack
app.post('/github-to-slack', async (req, res) => {
    const { action, pull_request } = req.body;
    
    if (action === 'opened') {
        await axios.post(process.env.SLACK_WEBHOOK, {
            text: `🚀 Novo PR: ${pull_request.title}`,
            attachments: [{
                title: pull_request.title,
                title_link: pull_request.html_url,
                text: pull_request.body
            }]
        });
    }
    res.sendStatus(200);
});

// Bitbucket → Teams
app.post('/bitbucket-to-teams', async (req, res) => {
    const { pullrequest } = req.body;
    
    await axios.post(process.env.TEAMS_WEBHOOK, {
        "@type": "MessageCard",
        "text": `Novo PR no Bitbucket: ${pullrequest.title}`,
        "potentialAction": [{
            "@type": "OpenUri",
            "name": "Ver PR",
            "targets": [{ "os": "default", "uri": pullrequest.links.html.href }]
        }]
    });
    res.sendStatus(200);
});
```

---

### 4. **CI/CD Unificado**

#### GitHub Actions + Bitbucket Pipelines
Crie workflows que funcionam em ambas as plataformas:

**GitHub Actions** (`.github/workflows/deploy.yml`):
```yaml
name: Deploy to AWS
on:
  push:
    branches: [main]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Deploy to AWS
        run: |
          # Seus comandos de deploy AWS
          aws s3 sync ./dist s3://bucket-name
```

**Bitbucket Pipelines** (`bitbucket-pipelines.yml`):
```yaml
image: node:14
pipelines:
  default:
    - step:
        name: Deploy to GCP
        script:
          - npm install
          - npm run build
          - gcloud app deploy
```

---

### 5. **Scripts de Automação de Tarefas Comuns**

#### Deploy Multi-Cloud
```bash
#!/bin/bash
# deploy.sh - Deploy para GCP ou AWS baseado no ambiente

source .env

if [ "$CLOUD_PROVIDER" == "gcp" ]; then
    echo "🚀 Deployando para GCP..."
    gcloud app deploy
elif [ "$CLOUD_PROVIDER" == "aws" ]; then
    echo "🚀 Deployando para AWS..."
    aws s3 sync ./dist s3://$AWS_BUCKET
    aws cloudfront create-invalidation --distribution-id $CF_DIST_ID --paths "/*"
fi
```

#### Notificação de Deploy
```bash
#!/bin/bash
# notify-deploy.sh - Notifica deploy em Slack ou Teams

source .env

if [ "$CHAT_PLATFORM" == "slack" ]; then
    curl -X POST $SLACK_WEBHOOK \
        -H 'Content-Type: application/json' \
        -d "{\"text\":\"✅ Deploy concluído com sucesso!\"}"
elif [ "$CHAT_PLATFORM" == "teams" ]; then
    curl -X POST $TEAMS_WEBHOOK \
        -H 'Content-Type: application/json' \
        -d '{"text":"✅ Deploy concluído com sucesso!"}'
fi
```

---

### 6. **Gerenciamento de Credenciais**

#### Usando AWS Secrets Manager + GCP Secret Manager
```bash
#!/bin/bash
# get-secrets.sh - Obtém secrets do provedor correto

source .env

if [ "$CLOUD_PROVIDER" == "aws" ]; then
    export DB_PASSWORD=$(aws secretsmanager get-secret-value \
        --secret-id db-password --query SecretString --output text)
elif [ "$CLOUD_PROVIDER" == "gcp" ]; then
    export DB_PASSWORD=$(gcloud secrets versions access latest \
        --secret="db-password")
fi
```

---

### 7. **Monitoramento Unificado**

#### Dashboard Cross-Platform
Use ferramentas como:
- **Grafana**: Conecta com CloudWatch (AWS) e Cloud Monitoring (GCP)
- **Datadog**: Suporta ambos os provedores
- **New Relic**: Multi-cloud monitoring

---

### 8. **Terraform Multi-Cloud**

Crie infraestrutura como código que funciona em ambos:

```hcl
# main.tf
variable "cloud_provider" {
  description = "Cloud provider: aws or gcp"
  type        = string
}

# Recursos AWS
resource "aws_s3_bucket" "app" {
  count = var.cloud_provider == "aws" ? 1 : 0
  bucket = "my-app-bucket"
}

# Recursos GCP
resource "google_storage_bucket" "app" {
  count   = var.cloud_provider == "gcp" ? 1 : 0
  name    = "my-app-bucket"
  project = var.gcp_project_id
}
```

---

### 9. **Aliases Git para Trabalho Multi-Empresa**

Adicione ao seu `~/.gitconfig`:

```ini
[alias]
    # Empresa 1 (Bitbucket)
    bb-push = "!git push bitbucket"
    bb-pull = "!git pull bitbucket"
    bb-status = "!git fetch bitbucket && git status"
    
    # Empresa 2 (GitHub)
    gh-push = "!git push github"
    gh-pull = "!git pull github"
    gh-status = "!git fetch github && git status"
    
    # Sincronização
    sync-all = "!git fetch --all && git merge bitbucket/main && git merge github/main"
```

---

### 10. **Template de Projeto Multi-Stack**

Crie uma estrutura de projeto que funciona em ambos os ambientes:

```
projeto/
├── .github/           # GitHub Actions
├── bitbucket-pipelines.yml
├── terraform/
│   ├── aws/
│   └── gcp/
├── scripts/
│   ├── deploy.sh
│   ├── switch-company.sh
│   └── sync-repos.sh
├── .env.empresa1
├── .env.empresa2
└── README.md
```

---

## 🛠️ Ferramentas Recomendadas

### Para Sincronização
- **Git**: Configuração de múltiplos remotes
- **GitHub Actions + Bitbucket Pipelines**: CI/CD em ambas plataformas

### Para Comunicação
- **Zapier/Make (Integromat)**: Bridge entre Slack e Teams
- **Microsoft Power Automate**: Integração nativa Teams
- **Slack Workflow Builder**: Automações no Slack

### Para Cloud
- **Terraform**: IaC multi-cloud
- **Pulumi**: Alternativa ao Terraform
- **Ansible**: Automação de configuração

### Para Monitoramento
- **Grafana**: Dashboard unificado
- **Datadog**: APM multi-cloud
- **Sentry**: Error tracking (funciona com ambos)

---

## 📝 Próximos Passos

1. **Escolha 2-3 ideias** que mais fazem sentido para seu workflow
2. **Implemente gradualmente** - não tente fazer tudo de uma vez
3. **Documente** suas configurações específicas
4. **Compartilhe** com sua equipe se aplicável

---

## 💡 Dicas Finais

- Use **SSH keys diferentes** para cada empresa (configure com `~/.ssh/config`)
- Mantenha **contextos separados** usando ferramentas como `direnv` ou `asdf`
- Considere usar **containers Docker** para garantir consistência entre ambientes
- Use **Git hooks** para validações automáticas antes de commits/pushes

---

**Criado em**: $(date)
**Autor**: Assistente de Integração Multi-Stack
