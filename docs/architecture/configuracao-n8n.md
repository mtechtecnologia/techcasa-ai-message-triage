# Configuração manual no n8n (versão com Gemini e Google Sheets)

Use somente dados fictícios. Mantenha o workflow desativado até concluir todos os passos e os testes.

## Pré-requisitos
- Instância `automaes-n8n-1` (n8n 2.47.7) em execução, acessada em `http://localhost:5678`.
- Workflow `workflows/techcasa-triagem.json` importado como novo workflow (ou o existente substituído pela versão nova).
- Versão anterior com stub preservada em `workflows/techcasa-triagem-stub.json`, para referência.

## Passos

1. **Credencial Gemini (Header Auth)**
   - Em Credenciais, crie um credencial do tipo Header Auth.
   - Nome do cabeçalho: `x-goog-api-key`. Valor: a sua chave do Gemini. Não grave a chave em arquivos do projeto.
   - No nó **Gemini - classificar**, selecione essa credencial. Ela substitui `PLACEHOLDER_GEMINI_CRED_ID`.

2. **Modelo e plano**
   - Confirme que `gemini-2.5-flash` está disponível no seu plano antes de testar. A disponibilidade do plano gratuito precisa ser conferida.
   - Se for trocar o modelo, altere apenas a URL do nó **Gemini - classificar**.

3. **Planilha de teste**
   - Crie uma planilha no Google Sheets com uma aba, por exemplo `Triagem`.
   - Na primeira linha, coloque os cabeçalhos: `data_hora`, `categoria`, `resposta`, `responder`, `motivo`, `mensagem`, `status`.
   - Use apenas mensagens fictícias. Retenção e acesso à planilha precisam ser definidos antes de qualquer dado real.

4. **Credencial Google Sheets**
   - Crie uma credencial do tipo Google Sheets OAuth2 com a sua conta. Siga o assistente do n8n para autorizar o acesso.
   - No nó **Registrar planilha**, selecione a credencial (substitui `PLACEHOLDER_SHEETS_CRED_ID`).
   - Em **Document**, escolha a planilha criada (substitui `PLACEHOLDER_ID_DA_PLANILHA`).
   - Em **Sheet**, escolha a aba `Triagem` (substitui `PLACEHOLDER_ABA`).

5. **Testes (sem ativar)**
   - Abra o nó **Webhook de entrada** e clique em *Listen for test event*, ou use *Executar* no canvas.
   - Teste os quatro casos fictícios de `tests/cases.json` (T01 a T04), um por vez, com a Test URL.
   - Resultados esperados: HTTP 200 com categoria Orçamento, Reclamação, Dúvida e Spam (Spam com `responder: false`).
   - Confira uma linha nova na planilha para cada caso.

6. **Antes de qualquer uso público**
   - Configure autenticação por cabeçalho no nó Webhook. Nenhum token está no projeto.
   - Só então considere ativar o workflow. Não use a URL de teste em produção.

## Pendências registradas
- Autenticação por cabeçalho no Webhook.
- Política de retenção e acesso à planilha.
- Disponibilidade do Gemini no plano gratuito.
- Se a planilha falhar, o webhook não responde ao cliente. Isso deve ser tratado antes do uso real.
