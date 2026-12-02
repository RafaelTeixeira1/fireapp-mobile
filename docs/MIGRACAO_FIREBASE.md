# Migração do Fireapp para um novo projeto Firebase

Este guia é para trocar o projeto Firebase do app por um projeto novo, criado numa conta Google que você controla. O código não tem nenhum ID de projeto, URL de banco ou chave escrita nele: tudo vem do arquivo `android/app/google-services.json`, que não fica no Git. Então a troca é só configuração, feita no console e na sua máquina.

## O que está ligado ao projeto Firebase

| Item | Onde fica | O que fazer |
| --- | --- | --- |
| Credenciais do app Android | `android/app/google-services.json` (fora do Git) | Baixar o arquivo do projeto novo |
| Credenciais do iOS (se for usar) | `ios/Runner/GoogleService-Info.plist` (fora do Git) | Baixar do projeto novo e adicionar no Xcode |
| Regras do Realtime Database | `database.rules.json` | Publicar no projeto novo |
| Ligação da CLI com o projeto | `.firebaserc` (criado pelo `firebase use`) | Criar apontando para o projeto novo e pode fazer commit dele |
| Usuários (Authentication) | No projeto antigo | Exportar, se ainda tiver acesso |
| Dados (`incendios`, `usuarios`, `shared_locations`) | No projeto antigo | Exportar, se ainda tiver acesso |

O pacote Android do app é `com.example.fire_app` e o bundle iOS é `com.example.fireApp`. Use esses valores ao registrar os apps no projeto novo.

## Passo a passo

### 1. Criar o projeto novo

1. Entre em https://console.firebase.google.com/ com a conta nova e clique em **Adicionar projeto**.
2. Em **Authentication → Método de login**, ative **E-mail/senha**.
3. Em **Realtime Database**, clique em **Criar banco de dados**. Escolha a região (por exemplo `us-central1`) e comece em **modo bloqueado**. As regras certas entram no passo 4.

### 2. Registrar o app Android e baixar o `google-services.json`

1. Em **Configurações do projeto → Seus apps**, adicione um app **Android** com o pacote `com.example.fire_app`.
2. Baixe o `google-services.json` e salve em `android/app/google-services.json`, substituindo o antigo.
3. Confira que o arquivo novo tem o campo `firebase_url`. Se o banco foi criado depois do app, baixe o arquivo de novo, senão o app não acha o Realtime Database.

O `main.dart` chama `Firebase.initializeApp()` sem opções, e o plugin do Google Services lê esse arquivo na hora do build. Não precisa mudar nada no código.

### 3. (Opcional) iOS

Se for rodar no iPhone, adicione um app **iOS** com o bundle `com.example.fireApp`, baixe o `GoogleService-Info.plist` e arraste para a pasta `Runner` dentro do Xcode (marcando o target Runner).

Também dá para usar `flutterfire configure`, que gera tudo de uma vez. Se usar, ele cria `lib/firebase_options.dart` (que está no `.gitignore`), e aí o `main.dart` precisa passar a chamar `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`. Só faça isso se quiser suportar web ou desktop.

### 4. Publicar as regras do banco

Com a [Firebase CLI](https://firebase.google.com/docs/cli) instalada, na raiz do repositório:

```bash
firebase login            # entre com a conta nova
firebase use --add        # escolha o projeto novo e dê o apelido "default"
firebase deploy --only database
```

O `firebase.json` já aponta para `database.rules.json`. As regras cobrem os três nós que o app usa:

- `incendios`: qualquer usuário logado lê; só quem criou pode editar ou apagar.
- `shared_locations`: qualquer usuário logado lê; cada ponto só pode ser criado com o `created_by` do próprio usuário e só ele pode editar ou apagar.
- `usuarios/{uid}`: cada usuário lê e escreve só o próprio perfil.

Se preferir não usar a CLI, copie o conteúdo de `database.rules.json` em **Realtime Database → Regras** e clique em **Publicar**.

### 5. (Só se usar login com Google) SHA-1 e SHA-256

Hoje o botão "Entrar com o google" ainda não faz nada, então este passo pode esperar. Quando ele for implementado, gere as chaves com:

```bash
cd android && ./gradlew signingReport
```

E cadastre o SHA-1 e o SHA-256 em **Configurações do projeto → Seus apps → app Android → Adicionar impressão digital**. Depois baixe o `google-services.json` de novo.

### 6. Trazer os dados antigos (só se ainda tiver acesso à conta antiga)

**Banco de dados:** no projeto antigo, vá em **Realtime Database → Dados**, clique nos três pontos e em **Exportar JSON**. No projeto novo, use **Importar JSON** no mesmo menu. A importação substitui tudo o que estiver no banco novo.

**Usuários:** com a CLI logada numa conta que tenha acesso aos dois projetos:

```bash
firebase auth:export usuarios.json --format=json --project ID_DO_PROJETO_ANTIGO
```

Para importar com as senhas funcionando, é preciso informar o hash do projeto antigo (em **Authentication → Usuários → menu ⋮ → Parâmetros de hash de senha**):

```bash
firebase auth:import usuarios.json --project ID_DO_PROJETO_NOVO \
  --hash-algo=SCRYPT --hash-key=... --salt-separator=... --rounds=8 --mem-cost=14
```

Os UIDs são mantidos, então os perfis em `usuarios/{uid}` e o `criadoPor` dos incêndios continuam batendo. Apague o `usuarios.json` depois, porque ele tem os e-mails e os hashes das senhas.

**Sem acesso à conta antiga:** o app começa com o banco vazio, e cada pessoa precisa se cadastrar de novo.

### 7. Testar

1. `flutter clean && flutter run`
2. Crie uma conta, abra **Meu Perfil**, cadastre um incêndio e adicione um ponto no mapa.
3. Confira no console que apareceram dados em `usuarios`, `incendios` e `shared_locations`.

## Observação de segurança

Um `google-services.json` do projeto antigo já foi versionado no passado e continua no histórico do Git. Depois que o projeto antigo deixar de ser usado, isso deixa de importar. Para o projeto novo, nunca faça commit do `google-services.json` (ele já está no `.gitignore`). Como reforço, você pode restringir a chave de API do projeto novo ao pacote Android no Google Cloud Console, em **APIs e serviços → Credenciais**.
