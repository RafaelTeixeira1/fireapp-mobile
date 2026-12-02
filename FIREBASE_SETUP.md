# Configuração do Firebase

## Arquivo de credenciais (google-services.json)

O arquivo `android/app/google-services.json` contém as credenciais do projeto Firebase e **não é versionado**. Para rodar o app:

1. Acesse o [Console do Firebase](https://console.firebase.google.com/) e abra (ou crie) o projeto.
2. Em **Configurações do projeto → Seus apps**, adicione um app Android com o pacote `com.example.fire_app`.
3. Baixe o `google-services.json` e salve em `android/app/google-services.json`.

O arquivo `android/app/google-services.json.example` mostra a estrutura esperada, sem dados reais.

# Regras do Firebase Realtime Database

As regras ficam em `database.rules.json` e são publicadas com a Firebase CLI:

```bash
firebase use --add            # escolha o projeto
firebase deploy --only database
```

Se aparecer **"Permission denied"** no app, quase sempre é porque as regras ainda não foram publicadas no projeto em uso.

Para trocar o app de projeto Firebase, veja [docs/MIGRACAO_FIREBASE.md](docs/MIGRACAO_FIREBASE.md).

## 📱 Estrutura dos Dados

Os dados são salvos no seguinte caminho:

```
/usuarios
  /{uid-do-usuario}
    ├── uid: "abc123..."
    ├── email: "usuario@email.com"
    ├── nome: "Nome do Usuário"
    ├── telefone: "62999999999"
    ├── localizacao: "Cidade, Estado"
    ├── receberNotificacoes: true
    ├── receberAlertas: true
    ├── dataCriacao: "2026-03-03T01:00:00.000Z"
    └── dataUltimaAtualizacao: "2026-03-03T01:45:00.000Z"
```

## 🔒 Segurança

Essas regras garantem que:
- ✅ Cada usuário só pode acessar seus próprios dados
- ✅ Ninguém pode ver dados de outros usuários
- ✅ Apenas usuários autenticados podem acessar o banco
- ✅ Alterações só podem ser feitas pelo próprio dono dos dados

## 🚨 IMPORTANTE

**NÃO** use estas regras em produção sem considerar:
- Validação de dados (tipo, tamanho, formato)
- Rate limiting
- Backup automático
- Monitoramento de uso

Para produção, considere usar regras mais restritivas com validação de schema.

---

**Arquivo de regras**: `database.rules.json`
