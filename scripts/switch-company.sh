#!/bin/bash
# switch-company.sh - Alterna entre configurações das empresas
# Uso: ./switch-company.sh [empresa1|empresa2]

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

COMPANY="${1:-}"

if [ -z "$COMPANY" ]; then
    echo -e "${YELLOW}Uso: ./switch-company.sh [empresa1|empresa2]${NC}"
    echo ""
    echo "Empresa 1: Bitbucket, GCP, Slack"
    echo "Empresa 2: GitHub, AWS, Teams"
    exit 1
fi

case "$COMPANY" in
    empresa1|1|e1)
        echo -e "${BLUE}🔄 Configurando para Empresa 1...${NC}"
        
        # Configurar Git
        git config user.email "${GIT_EMAIL_EMP1:-seu.email@empresa1.com}"
        git config user.name "${GIT_NAME_EMP1:-Seu Nome - Empresa 1}"
        
        # Copiar arquivo de ambiente se existir
        if [ -f ".env.empresa1" ]; then
            cp .env.empresa1 .env
            echo -e "${GREEN}✅ Arquivo .env atualizado${NC}"
        fi
        
        # Configurar variáveis de ambiente
        export REPO_TYPE=bitbucket
        export CLOUD_PROVIDER=gcp
        export CHAT_PLATFORM=slack
        
        echo -e "${GREEN}✅ Configurado para Empresa 1${NC}"
        echo -e "   📦 Repositório: Bitbucket"
        echo -e "   ☁️  Cloud: GCP"
        echo -e "   💬 Chat: Slack"
        ;;
        
    empresa2|2|e2)
        echo -e "${BLUE}🔄 Configurando para Empresa 2...${NC}"
        
        # Configurar Git
        git config user.email "${GIT_EMAIL_EMP2:-seu.email@empresa2.com}"
        git config user.name "${GIT_NAME_EMP2:-Seu Nome - Empresa 2}"
        
        # Copiar arquivo de ambiente se existir
        if [ -f ".env.empresa2" ]; then
            cp .env.empresa2 .env
            echo -e "${GREEN}✅ Arquivo .env atualizado${NC}"
        fi
        
        # Configurar variáveis de ambiente
        export REPO_TYPE=github
        export CLOUD_PROVIDER=aws
        export CHAT_PLATFORM=teams
        
        echo -e "${GREEN}✅ Configurado para Empresa 2${NC}"
        echo -e "   📦 Repositório: GitHub"
        echo -e "   ☁️  Cloud: AWS"
        echo -e "   💬 Chat: Teams"
        ;;
        
    *)
        echo -e "${YELLOW}❌ Empresa inválida: $COMPANY${NC}"
        echo "Use: empresa1 ou empresa2"
        exit 1
        ;;
esac

# Mostrar configuração atual do Git
echo ""
echo -e "${BLUE}📋 Configuração Git atual:${NC}"
echo "   Email: $(git config user.email)"
echo "   Nome: $(git config user.name)"
