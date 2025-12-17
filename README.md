# condominio

## 🚀 Integração Multi-Stack

Este projeto inclui scripts e configurações para trabalhar eficientemente entre diferentes stacks de empresas.

### 📚 Documentação

- **[IDEIAS_INTEGRACAO_STACKS.md](./IDEIAS_INTEGRACAO_STACKS.md)** - Guia completo com ideias de integração
- **[scripts/README.md](./scripts/README.md)** - Documentação dos scripts disponíveis

### ⚡ Início Rápido

1. **Configure SSH keys para múltiplas empresas:**
   ```bash
   ./scripts/setup-ssh-keys.sh
   ```

2. **Configure os remotes Git:**
   ```bash
   ./scripts/setup-git-remotes.sh
   ```

3. **Configure variáveis de ambiente:**
   ```bash
   cp .env.example .env.empresa1
   cp .env.example .env.empresa2
   # Edite os arquivos com suas configurações
   ```

4. **Troque entre empresas:**
   ```bash
   ./scripts/switch-company.sh empresa1  # ou empresa2
   ```

### 🛠️ Scripts Disponíveis

- `setup-ssh-keys.sh` - Gera SSH keys separadas para cada empresa
- `setup-git-remotes.sh` - Configura múltiplos remotes Git
- `switch-company.sh` - Alterna entre configurações das empresas
- `sync-repos.sh` - Sincroniza código entre Bitbucket e GitHub
- `deploy.sh` - Deploy para GCP ou AWS

Veja [scripts/README.md](./scripts/README.md) para mais detalhes.