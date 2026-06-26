# ClickUp Sprint Report

Sistema Rails que se conecta à API do ClickUp para exportar dados de sprints em CSV.

## Funcionalidades

1. Lista todos os projetos (pastas/folders) disponíveis no workspace
2. Ao selecionar um projeto, lista todas as sprints (lists) da mais recente para a mais antiga
3. Permite exportar qualquer sprint como CSV com todos os dados das tasks

## Configuração

### 1. Obter o API Token do ClickUp

1. Acesse ClickUp → Settings → Apps
2. Em "API Token", clique em "Generate" ou "Regenerate"
3. Copie o token gerado

### 2. Obter o Team ID (Workspace ID)

1. Acesse o ClickUp no browser
2. O Team ID está na URL: `https://app.clickup.com/{team_id}/...`

Ou via API:
```bash
curl -H "Authorization: SEU_TOKEN" https://api.clickup.com/api/v2/team
```

### 3. Configurar variáveis de ambiente

```bash
cp .env.example .env
```

Edite o `.env` com seus dados:
```
CLICKUP_API_TOKEN=pk_xxxxxxx
CLICKUP_TEAM_ID=1234567
```

### 4. Instalar dependências e rodar

```bash
bundle install
bin/dev
```

O app estará disponível em `http://localhost:3000`.

## Dados exportados no CSV

O CSV gerado contém as seguintes colunas (separador: `;`):

- Task ID
- Task Name
- Status
- Priority
- Assignees
- Tags
- Due Date
- Start Date
- Time Estimate (hours)
- Time Spent (hours)
- Date Created
- Date Updated
- Date Closed
- Creator
- Custom Fields
- URL

## Tecnologias

- Ruby 3.3.4
- Rails 8.0.5
- Tailwind CSS 4
- HTTParty (client HTTP)
- ClickUp API v2
