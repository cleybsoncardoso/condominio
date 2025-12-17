#!/bin/bash
# setup-ssh-keys.sh - Gera e configura SSH keys para múltiplas empresas
# Uso: ./setup-ssh-keys.sh

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🔐 Configuração de SSH Keys para Múltiplas Empresas${NC}\n"

SSH_DIR="$HOME/.ssh"
CONFIG_FILE="$SSH_DIR/config"

# Criar diretório .ssh se não existir
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# Verificar se já existem keys
if [ -f "$SSH_DIR/id_rsa_empresa1" ]; then
    echo -e "${YELLOW}⚠️  SSH key para Empresa 1 já existe${NC}"
    read -p "Deseja gerar uma nova? (s/N): " REGENERATE
    if [[ ! "$REGENERATE" =~ ^[Ss]$ ]]; then
        SKIP_EMP1=true
    fi
fi

if [ -f "$SSH_DIR/id_rsa_empresa2" ]; then
    echo -e "${YELLOW}⚠️  SSH key para Empresa 2 já existe${NC}"
    read -p "Deseja gerar uma nova? (s/N): " REGENERATE
    if [[ ! "$REGENERATE" =~ ^[Ss]$ ]]; then
        SKIP_EMP2=true
    fi
fi

# Gerar key para Empresa 1 (Bitbucket)
if [ -z "$SKIP_EMP1" ]; then
    echo -e "\n${BLUE}📝 Gerando SSH key para Empresa 1 (Bitbucket)...${NC}"
    read -p "Email da Empresa 1: " EMAIL_EMP1
    
    ssh-keygen -t rsa -b 4096 -C "$EMAIL_EMP1" -f "$SSH_DIR/id_rsa_empresa1" -N ""
    chmod 600 "$SSH_DIR/id_rsa_empresa1"
    
    echo -e "${GREEN}✅ SSH key para Empresa 1 gerada!${NC}"
    echo -e "${YELLOW}📋 Adicione esta chave pública ao Bitbucket:${NC}"
    echo ""
    cat "$SSH_DIR/id_rsa_empresa1.pub"
    echo ""
    read -p "Pressione Enter após adicionar a chave ao Bitbucket..."
fi

# Gerar key para Empresa 2 (GitHub)
if [ -z "$SKIP_EMP2" ]; then
    echo -e "\n${BLUE}📝 Gerando SSH key para Empresa 2 (GitHub)...${NC}"
    read -p "Email da Empresa 2: " EMAIL_EMP2
    
    ssh-keygen -t rsa -b 4096 -C "$EMAIL_EMP2" -f "$SSH_DIR/id_rsa_empresa2" -N ""
    chmod 600 "$SSH_DIR/id_rsa_empresa2"
    
    echo -e "${GREEN}✅ SSH key para Empresa 2 gerada!${NC}"
    echo -e "${YELLOW}📋 Adicione esta chave pública ao GitHub:${NC}"
    echo ""
    cat "$SSH_DIR/id_rsa_empresa2.pub"
    echo ""
    read -p "Pressione Enter após adicionar a chave ao GitHub..."
fi

# Configurar arquivo SSH config
echo -e "\n${BLUE}⚙️  Configurando ~/.ssh/config...${NC}"

if [ ! -f "$CONFIG_FILE" ]; then
    touch "$CONFIG_FILE"
    chmod 600 "$CONFIG_FILE"
fi

# Adicionar configuração se não existir
if ! grep -q "Host bitbucket-empresa1" "$CONFIG_FILE" 2>/dev/null; then
    cat >> "$CONFIG_FILE" << EOF

# Empresa 1 - Bitbucket
Host bitbucket-empresa1
    HostName bitbucket.org
    User git
    IdentityFile ~/.ssh/id_rsa_empresa1
    IdentitiesOnly yes
EOF
    echo -e "${GREEN}✅ Configuração Bitbucket adicionada${NC}"
fi

if ! grep -q "Host github-empresa2" "$CONFIG_FILE" 2>/dev/null; then
    cat >> "$CONFIG_FILE" << EOF

# Empresa 2 - GitHub
Host github-empresa2
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_rsa_empresa2
    IdentitiesOnly yes
EOF
    echo -e "${GREEN}✅ Configuração GitHub adicionada${NC}"
fi

echo -e "\n${GREEN}✨ Configuração SSH concluída!${NC}"
echo -e "\n${BLUE}💡 Próximos passos:${NC}"
echo "   1. Use 'git@bitbucket-empresa1:empresa/repo.git' para repositórios Bitbucket"
echo "   2. Use 'git@github-empresa2:empresa/repo.git' para repositórios GitHub"
echo "   3. Teste com: ssh -T git@bitbucket-empresa1"
echo "   4. Teste com: ssh -T git@github-empresa2"
