# Usamos a imagem oficial leve do Node.js baseada em Alpine Linux
FROM node:20-alpine

# Definimos a pasta de trabalho padrão dentro do contêiner
WORKDIR /app

# Mantemos o contêiner ativo pronto para receber comandos
CMD ["sh"]