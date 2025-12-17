#!/bin/bash
# deploy.sh - Deploy para GCP ou AWS baseado no ambiente
# Uso: ./deploy.sh [empresa1|empresa2]

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

COMPANY="${1:-}"

# Detectar empresa baseado no arquivo .env ou argumento
if [ -f ".env" ]; then
    source .env
    if [ -z "$COMPANY" ]; then
        if [ "$CLOUD_PROVIDER" == "gcp" ]; then
            COMPANY="empresa1"
        elif [ "$CLOUD_PROVIDER" == "aws" ]; then
            COMPANY="empresa2"
        fi
    fi
fi

case "$COMPANY" in
    empresa1|1|e1|gcp)
        echo -e "${BLUE}🚀 Deployando para GCP (Empresa 1)...${NC}"
        
        # Verificar se gcloud está instalado
        if ! command -v gcloud &> /dev/null; then
            echo -e "${RED}❌ gcloud CLI não encontrado${NC}"
            exit 1
        fi
        
        # Build (ajuste conforme seu projeto)
        echo -e "${BLUE}📦 Construindo aplicação...${NC}"
        # npm run build  # Descomente se necessário
        
        # Deploy para GCP
        echo -e "${BLUE}☁️  Fazendo deploy para GCP...${NC}"
        # gcloud app deploy  # Descomente e ajuste conforme necessário
        
        echo -e "${GREEN}✅ Deploy para GCP concluído!${NC}"
        ;;
        
    empresa2|2|e2|aws)
        echo -e "${BLUE}🚀 Deployando para AWS (Empresa 2)...${NC}"
        
        # Verificar se AWS CLI está instalado
        if ! command -v aws &> /dev/null; then
            echo -e "${RED}❌ AWS CLI não encontrado${NC}"
            exit 1
        fi
        
        # Build (ajuste conforme seu projeto)
        echo -e "${BLUE}📦 Construindo aplicação...${NC}"
        # npm run build  # Descomente se necessário
        
        # Deploy para AWS S3
        if [ -n "$AWS_BUCKET" ]; then
            echo -e "${BLUE}☁️  Fazendo upload para S3...${NC}"
            # aws s3 sync ./dist s3://$AWS_BUCKET  # Descomente se necessário
            
            # Invalidar CloudFront se configurado
            if [ -n "$CF_DIST_ID" ]; then
                echo -e "${BLUE}🔄 Invalidando cache CloudFront...${NC}"
                # aws cloudfront create-invalidation --distribution-id $CF_DIST_ID --paths "/*"
            fi
        else
            echo -e "${YELLOW}⚠️  Variável AWS_BUCKET não configurada${NC}"
        fi
        
        echo -e "${GREEN}✅ Deploy para AWS concluído!${NC}"
        ;;
        
    *)
        echo -e "${YELLOW}Uso: ./deploy.sh [empresa1|empresa2]${NC}"
        echo ""
        echo "Ou configure o arquivo .env com CLOUD_PROVIDER=gcp ou CLOUD_PROVIDER=aws"
        exit 1
        ;;
esac
