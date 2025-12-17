#!/bin/bash
# setup-git-remotes.sh - Configura múltiplos remotes Git
# Uso: ./setup-git-remotes.sh

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🔧 Configuração de Remotes Git${NC}\n"

# Solicitar URLs dos repositórios
read -p "URL do repositório Bitbucket (ou Enter para pular): " BITBUCKET_URL
read -p "URL do repositório GitHub (ou Enter para pular): " GITHUB_URL

# Configurar Bitbucket
if [ -n "$BITBUCKET_URL" ]; then
    if git remote | grep -q "^bitbucket$"; then
        echo -e "${YELLOW}⚠️  Remote 'bitbucket' já existe. Atualizando...${NC}"
        git remote set-url bitbucket "$BITBUCKET_URL"
    else
        git remote add bitbucket "$BITBUCKET_URL"
    fi
    echo -e "${GREEN}✅ Remote Bitbucket configurado${NC}"
fi

# Configurar GitHub
if [ -n "$GITHUB_URL" ]; then
    if git remote | grep -q "^github$"; then
        echo -e "${YELLOW}⚠️  Remote 'github' já existe. Atualizando...${NC}"
        git remote set-url github "$GITHUB_URL"
    else
        git remote add github "$GITHUB_URL"
    fi
    echo -e "${GREEN}✅ Remote GitHub configurado${NC}"
fi

# Mostrar configuração atual
echo -e "\n${BLUE}📋 Remotes configurados:${NC}"
git remote -v

echo -e "\n${GREEN}✨ Configuração concluída!${NC}"
echo -e "\n${BLUE}💡 Dicas:${NC}"
echo "   - Use 'git push bitbucket main' para enviar ao Bitbucket"
echo "   - Use 'git push github main' para enviar ao GitHub"
echo "   - Use './sync-repos.sh' para sincronizar entre ambos"
