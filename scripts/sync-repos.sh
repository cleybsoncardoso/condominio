#!/bin/bash
# sync-repos.sh - Sincroniza código entre Bitbucket e GitHub
# Uso: ./sync-repos.sh [bitbucket-to-github|github-to-bitbucket|both]

set -e

BITBUCKET_REMOTE="bitbucket"
GITHUB_REMOTE="github"
MAIN_BRANCH="main"

# Cores para output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔄 Sincronização de Repositórios${NC}"

# Verificar se os remotes existem
if ! git remote | grep -q "^${BITBUCKET_REMOTE}$"; then
    echo -e "${YELLOW}⚠️  Remote 'bitbucket' não encontrado${NC}"
    echo "Adicione com: git remote add bitbucket <url>"
    exit 1
fi

if ! git remote | grep -q "^${GITHUB_REMOTE}$"; then
    echo -e "${YELLOW}⚠️  Remote 'github' não encontrado${NC}"
    echo "Adicione com: git remote add github <url>"
    exit 1
fi

# Função para sincronizar de Bitbucket para GitHub
sync_bitbucket_to_github() {
    echo -e "\n${BLUE}📥 Buscando atualizações do Bitbucket...${NC}"
    git fetch ${BITBUCKET_REMOTE}
    
    echo -e "${BLUE}🔄 Mesclando alterações...${NC}"
    git checkout ${MAIN_BRANCH}
    git merge ${BITBUCKET_REMOTE}/${MAIN_BRANCH} || {
        echo -e "${YELLOW}⚠️  Conflitos detectados. Resolva manualmente.${NC}"
        exit 1
    }
    
    echo -e "${BLUE}📤 Enviando para GitHub...${NC}"
    git push ${GITHUB_REMOTE} ${MAIN_BRANCH}
    
    echo -e "${GREEN}✅ Sincronização Bitbucket → GitHub concluída!${NC}"
}

# Função para sincronizar de GitHub para Bitbucket
sync_github_to_bitbucket() {
    echo -e "\n${BLUE}📥 Buscando atualizações do GitHub...${NC}"
    git fetch ${GITHUB_REMOTE}
    
    echo -e "${BLUE}🔄 Mesclando alterações...${NC}"
    git checkout ${MAIN_BRANCH}
    git merge ${GITHUB_REMOTE}/${MAIN_BRANCH} || {
        echo -e "${YELLOW}⚠️  Conflitos detectados. Resolva manualmente.${NC}"
        exit 1
    }
    
    echo -e "${BLUE}📤 Enviando para Bitbucket...${NC}"
    git push ${BITBUCKET_REMOTE} ${MAIN_BRANCH}
    
    echo -e "${GREEN}✅ Sincronização GitHub → Bitbucket concluída!${NC}"
}

# Processar argumentos
case "${1:-both}" in
    bitbucket-to-github|bb-to-gh)
        sync_bitbucket_to_github
        ;;
    github-to-bitbucket|gh-to-bb)
        sync_github_to_bitbucket
        ;;
    both|*)
        sync_bitbucket_to_github
        sync_github_to_bitbucket
        ;;
esac

echo -e "\n${GREEN}✨ Sincronização completa!${NC}"
