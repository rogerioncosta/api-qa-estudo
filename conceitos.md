# INSTRUÇÕES DOCKER

*Dockerfile* (A receita): É o arquivo de texto que você escreveu na pasta do projeto dizendo o que montar (ex.: "pegue o node:20-alpine, crie a pasta /app..."). Se você apagar o Dockerfile depois, a imagem já criada continua existindo no Docker.

*Imagem* (O prato pronto / molde): É o pacote gerado quando você executa o comando de build (docker build) lendo esse Dockerfile. Ela fica guardada no Docker e serve de base para criar quantos contêineres você quiser.

*Contêiner* (A porção servida na mesa / instância rodando): É o ambiente ativo criado a partir daquela imagem quando você roda um comando como docker run.

### Passos
*Passo 1:* Transformar a receita (Dockerfile) em uma Imagem
Abra o PowerShell na pasta do seu projeto (onde está o Dockerfile) e rode:

```Bash
    docker build -t api-qa-manual .
```

Repare em três detalhes desse comando:

docker build: manda o Docker ler o Dockerfile e montar a imagem.

-t api-qa-manual: dá um nome (uma tag) para essa imagem ficar fácil de reconhecer.

. (o ponto no final): indica que o contexto/pasta atual é onde o Docker deve procurar o Dockerfile.

O que você vai ver acontecer:
O terminal vai rodar passo a passo 
- (FROM node:20-alpine, 
- WORKDIR /app, CMD ["sh"]) 
- e, ao final, a imagem api-qa-manual vai aparecer na aba Images do Docker Desktop.

O Dockerfile só é necessário quando você vai criar uma imagem nova do zero (docker build), como você fez para a sua imagem api-qa-manual.

*Passo 2:* Subir um Contêiner a partir dessa Imagem (com a pasta espelhada)
Agora que a imagem existe, vamos criar e iniciar um contêiner a partir dela, ligando sua pasta local do Windows ao /app dentro do contêiner:

```Bash
    docker run -it --rm --name api-qa-cont -p 3000:3000 -v ${PWD}:/app api-qa-manual
```

Olhe o que cada parte faz:  

-it: abre o terminal interativo para você conversar direto com o shell do contêiner.

--rm: assim que você sair do contêiner, ele é apagado automaticamente para não ficar lixo parado.

--name api-qa-cont: dá um nome legível ao contêiner em vez de um nome aleatório.

-p 3000:3000: conecta a porta 3000 do Windows à porta 3000 do contêiner.

-v ${PWD}:/app: espelha a pasta atual do seu Windows dentro de /app no contêiner.

O que você vai ver acontecer:
O prompt do PowerShell vai mudar para o prompt do Linux dentro do contêiner (algo como /app #), e na aba Containers do Docker Desktop você verá api-qa-cont rodando.

Passo 3: Conferir que está tudo isolado e conectado
Já dentro do terminal do contêiner, rode estes dois comandos para observar o ambiente:

```Bash
    node -v
    pwd
    ls -la
```
node -v mostra a versão do Node rodando lá dentro (mesmo sem Node instalado no Windows).

pwd confirma que você está em /app.

ls -la mostra os arquivos que vieram da sua pasta no Windows (como o Dockerfile).
