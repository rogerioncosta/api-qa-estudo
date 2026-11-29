# Como utilizar o git e sincronizar com git hub dentro do Docker sem sujar o Windows:

Usando Git de forma isolada: Se quiser versionar por linha de comando (git add, git commit, git push) sem instalar Git nem Node.js no Windows, dá para rodar o Git dentro de um contêiner Linux/Docker ou em um ambiente isolado, mantendo o host limpo.

1. Rodar o Git dentro de um contêiner Docker (mais alinhado ao seu fluxo atual)
Como você já está usando o Docker Desktop e montando a pasta do projeto dentro do contêiner, você pode usar uma imagem leve com Git (como alpine/git ou incluir git no seu Dockerfile).

Vantagem: O Git fica isolado dentro do contêiner, enquanto os arquivos do projeto continuam na pasta do Windows via volume (-v).

Detalhe importante: Para fazer git push via HTTPS ou SSH, você precisará configurar suas credenciais ou chave dentro do contêiner (ou montar a pasta de configuração/chave com cuidado).

Para usar o Git dentro do contêiner Docker sem instalar nada no Windows, o jeito mais limpo e rápido sem alterar o Dockerfile agora é rodar um contêiner temporário com a imagem oficial alpine/git, montando a pasta do seu projeto no Windows.

Como o volume (-v) espelha a pasta do Windows para dentro do contêiner, qualquer arquivo que você criar ou alterar no Windows aparece lá dentro — e os comandos git ficam isolados dentro do contêiner.

1. Abrir um shell com Git dentro do contêiner:
Terminal no Windows.No PowerShell, dentro da pasta do seu projeto, execute:

```Bash 
docker run -it --rm --entrypoint sh -v ${PWD}:/git -w /git alpine/git
```
Verification: O prompt muda para o terminal do contêiner (/git #) e git --version retorna a versão instalada lá dentro.

O que acontece na primeira execução sem nada baixado
Download automático: o Docker busca alpine/git no Docker Hub, salva a imagem localmente e já cria o contêiner em seguida.
Pasta e histórico: se a pasta ainda não tinha .git, você podia rodar git init lá dentro; se já tinha, o -v ${PWD}:/git já levava tudo para dentro do contêiner.
Limpeza automática: por causa do --rm, ao sair (exit), o contêiner é apagado e a imagem alpine/git fica salva para próximas vezes.

2. Identificar seu nome e e-mail no Git: 
Dentro do contêiner
Antes de fazer o primeiro commit dentro do contêiner, configure sua identidade local daquele ambiente:

```Bash
git config --global user.name "Seu Nome"
git config --global user.email "seu-email@exemplo.com"
```

Verification: O comando git config --list exibe o user.name e o user.email configurados.

3. Inicializar, adicionar e fazer commit:
Versionar o arquivo .md
Com o seu arquivo .md já na pasta do projeto, execute dentro do contêiner:

```Bash
git init
git add .
git commit -m "docs: adiciona instrucoes do ambiente"
```

Verification: O comando git status mostra a branch ativa e informa que não há alterações pendentes de commit.

Observação sobre git push para o GitHub
Para enviar (git push) ao GitHub de dentro do contêiner, o repositório remoto precisa estar configurado (git remote add origin ...) e você precisará autenticar (por exemplo, usando um Personal Access Token via HTTPS ou uma chave SSH configurada no ambiente). Como o contêiner com --rm é descartável, qualquer configuração feita apenas dentro dele some ao sair — a menos que você passe credenciais/configurações no momento do uso ou guarde isso num volume/script próprio.

```Bash
git --version && ls -la
```

O repositório local deve ter sido inicializado na branch master, os arquivos Dockerfile e conceitos.md foram incluídos no commit b2028d3 e a árvore de trabalho está limpa (working tree clean), tudo dentro do contêiner sem instalar nada no Windows.

A partir daqui, você pode enviar o histórico para o GitHub ou sair do contêiner do Git para subir o contêiner da imagem api-qa-manual e começar a trabalhar com o Node.js.

1. Conectar ao repositório remoto no GitHub:
Opcional — no contêiner /git #
Se já tiver criado um repositório vazio no GitHub, associe a URL remota e envie a branch (lembrando que o GitHub costuma usar main ou aceitar master):

Antes de dar push, deve configurar um token pra usar no lugar da senha

Gerar um token com permissão de escrita no repositório:
Navegador (GitHub)
Vá em Settings > Developer settings > Personal access tokens:Em Fine-grained tokens, crie um token com Resource owner em rogerioncosta, Repository access em Only select repositories > api-qa-estudo, e Repository permissions > Contents em Read and write.

Verification: A linha Contents aparece na tabela de permissões logo abaixo de Metadata.

Ou em Tokens (classic), gere um token marcando o escopo repo.
Copie o token gerado.
Verification: O token foi gerado e copiado antes de sair da tela.

`Geramente esses tokens podem ter uma validade de 30 dias ou quanto for definido`

```Bash
git remote add origin https://github.com/SEU-USUARIO/SEU-REPO.git
git push -u origin master
```

Verification: O Git solicita ou usa suas credenciais/token e confirma o envio dos objetos e da referência da branch para o GitHub.

2. Encerrar o shell do alpine/git:
Sair do contêiner do Git
Quando terminar os comandos de Git, saia do contêiner (como ele foi iniciado com --rm, será removido automaticamente):

Verification: O prompt volta para o terminal do Windows 
(PS C:\Users\rogerio\Documents\api-qa-estudo>).

Em images no Docker ainda tenho alpine/git mesmo rodando exit

Isso é esperado: o --rm apaga o contêiner quando você roda exit, mas não apaga a imagem (alpine/git) que ficou salva no disco após o docker pull. A imagem continua lá caso você precise rodar comandos Git novamente sem baixar tudo de novo.   

Se quiser remover a imagem alpine/git para liberar espaço agora, você pode apagar pela aba Images do Docker Desktop ou pelo PowerShell.

1. Remover a imagem alpine/git
No PowerShell, execute:

PowerShell
docker rmi alpine/git

Verification: O terminal exibe linhas Untagged: e Deleted: para a imagem alpine/git.

2. Confirmar que a imagem sumiu:
PowerShell ou Docker Desktop.Rode:

```PowerShell
docker images
```

Verification: alpine/git não aparece mais na lista, enquanto api-qa-manual continua intacta.

Se o docker rmi avisar que algum contêiner ainda usa a imagem, remova primeiro esse contêiner parado (docker rm <ID_OU_NOME>) antes de tentar de novo.

Como você manteve a imagem alpine/git e já inicializou o repositório na pasta do projeto (api-qa-estudo), o fluxo para futuras alterações continua sem instalar nada no Windows: você edita os arquivos normalmente, abre o contêiner alpine/git montando a pasta, faz add, commit e push (usando o seu usuário e o token com permissão Contents em Read and write no GitHub), e depois sai com exit.

Como a pasta .git já existe na raiz do projeto, você não precisa rodar git init de novo.

1. Abrir o contêiner alpine/git na pasta do projeto:PowerShell no Windows.Com o terminal no diretório do projeto, execute:PowerShelldocker run -it --rm --entrypoint sh -v ${PWD}:/git -w /git alpine/git

Verification: O prompt muda para /git # e git status mostra as alterações feitas nos arquivos.

2. Adicionar alterações e registrar o commit:
Dentro do contêiner (/git #)
Inclua os arquivos modificados ou criados e grave o commit com mensagem descritiva:

```Bash
git add .
git commit -m "feat: descreve a alteracao feita"
```

Verification: git status informa que não há alterações pendentes na árvore de trabalho e git log -n 1 exibe o novo commit.

3. Enviar o commit para o GitHub:
Dentro do contêiner (/git #)
Envie a branch atual (ajuste o nome da branch se tiver mudado de master para main):

```Bash
git push origin master
```

Informe seu usuário do GitHub e o token válido em Password.Verification: A saída confirma o envio da branch para o repositório remoto sem erro.