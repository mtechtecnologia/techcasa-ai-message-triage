# Decisões do projeto

Registro das decisões tomadas antes da implementação. Itens marcados como "Pendente" dependem de confirmação do responsável.

## 1. Instância do n8n
Status: Confirmado. Instância: `automaes-n8n-1`, porta 5678, versão n8n 2.47.7 (verificada em 10/12/2026 com `docker exec automaes-n8n-1 n8n --version`). Postgres e Redis do mesmo stack foram iniciados junto, com `docker start`. Nenhuma credencial ou webhook foi configurado.
Candidatas, pela saída de `docker ps -a` em 10/12/2026: `automacao-n8n-1` (imagem `n8nio/n8n:latest`, status Created, nunca iniciada) e `automaes-n8n-1` (imagem `n8nio/n8n:latest`, status Exited há 26 horas). A tag `latest` não indica a versão exata; a versão deve ser confirmada antes da integração. O stack `evolution` (Evolution API, Postgres e Redis) está em execução e não faz parte deste projeto.
A instância e a versão serão confirmadas antes de qualquer integração. Nenhuma stack Docker será iniciada, parada, importada ou alterada por este projeto até essa confirmação.

## 2. Provedor de IA
Status: Decidido (provedor inicial), Pendente (disponibilidade).
Provedor inicial: Gemini. A chave, quando for necessária, ficará somente nas credenciais do n8n. Nunca em arquivos do projeto. A disponibilidade do plano gratuito precisa ser conferida antes da implementação.

## 3. Autenticação do webhook
Status: Decidido.
Autenticação por cabeçalho é obrigatória para qualquer uso fora de testes locais. Nenhum token é criado ou gravado no projeto. Para testes locais, a documentação descreverá como testar sem expor URL pública. O webhook não será ativado.

## 4. Resposta ao cliente
Status: Decidido.
Nesta versão, o fluxo devolve classificação e resposta no retorno do webhook e registra o resultado. Não há envio por WhatsApp, Instagram, Gmail ou outro canal externo. Spam não recebe resposta.

## 5. Planilha e dados pessoais
Status: Decidido (escopo), Pendente (retenção e acesso).
Serão registrados somente data/hora, categoria, resposta, status e a mensagem necessária à avaliação. Não serão registrados nome, telefone ou `customer_id` real. Apenas mensagens fictícias serão usadas. Retenção e controle de acesso à planilha precisam ser definidos antes de qualquer uso com dados reais.

## 6. Tratamento de erros
Status: Proposto (não implementado).
- Entrada inválida (ex.: mensagem vazia ou ausente): HTTP 400, sem chamada à IA e sem resposta ao cliente.
- Falha do provedor de IA: HTTP 503, sem resposta ao cliente, com registro de erro.
- Saída da IA fora do formato ou com categoria inválida: HTTP 502, sem resposta ao cliente.
- Registros de erro nunca incluem tokens, segredos ou conteúdo pessoal.

## 7. Ambiguidade e injeção de prompt
Status: Decidido.
As quatro categorias são mantidas. Mensagens ambíguas ou de baixa confiança são classificadas como Dúvida, com pedido de esclarecimento e sem afirmações não verificadas. Mensagens são tratadas como dados não confiáveis. Casos fictícios de injeção de prompt foram acrescentados em `tests/cases_extra.json`.

## 8. Testes
Status: Decidido.
A execução inicial será manual, no n8n, com casos fictícios, quando a instância for confirmada. Por enquanto, apenas os casos são preparados. Nenhuma chamada externa é feita.

## 9. Posicionamento do portfólio
Status: Decidido.
A TechCasa é uma empresa fictícia. O projeto é apresentado como demonstração acadêmica e de portfólio, sem sugerir sistema em produção.

## 10. Resultado dos testes locais (stub, dados fictícios)
Status: Registrado em 10/12/2026.
Workflow `TechCasa - Triagem de mensagens (sanitizado)` importado no n8n 2.47.7 (`automaes-n8n-1`), mantido desativado e não publicado. Testes feitos pela Test URL local (`/webhook-test/techcasa/triage`), com os quatro casos fictícios de `tests/cases.json`, usando o nó de classificação stub.

| Caso | HTTP | categoria | responder | Resultado |
|---|---|---|---|---|
| T01 | 200 | Orçamento | true | Passou |
| T02 | 200 | Reclamação | true | Passou |
| T03 | 200 | Dúvida | true | Passou |
| T04 | 200 | Spam | false (resposta vazia) | Passou |

Observação: na primeira tentativa, o modo "Listen for test event" disparou só o nó Webhook. Usar "Executar" no canvas rodou o fluxo inteiro. O JSON não precisou de correção.

Pendências continuam abertas: classificação com Gemini (substituir o stub), credenciais no n8n (nenhuma foi criada), autenticação por cabeçalho no Webhook (obrigatória antes de qualquer uso público), política de retenção e acesso à planilha, e o nó de registro em planilha, ainda não incluído.

## 11. Versão atual com Gemini e Google Sheets (teste local, 10/12/2026)
Status: Registrado. Workflow `TechCasa - Triagem de mensagens (higienizado)` (id `qh5A1hbHnIzpspLN`) segue desativado e não publicado.

Configuração atual no n8n:
- Classificação: nó "Gêmeos - classificar" (HTTP Request) chamando o modelo `gemini-3.5-flash-lite` via `generateContent`, com a chave apenas na credencial do n8n (Header Auth). Nenhum recurso pago ou grounding habilitado.
- Retentativas: "Tentar novamente em caso de falha" ativo, máximo de 3 tentativas (a original mais 2 novas), espera de 1000 ms. Após a última falha, o fluxo segue para a saída de erro e retorna 503 sem enviar resposta e sem gravar linha.
- Prompt: revisado para (a) não pedir CPF nem outros dados pessoais em reclamações; (b) não inventar preços, formas de pagamento, prazos, garantias ou políticas da TechCasa, fazendo uma pergunta neutra e curta quando faltar informação; (c) manter Spam com resposta vazia e `responder: false`. Cópia em `prompts/triage_pt-BR.md`.
- Planilha: nó "Planilha de registro" (Google Sheets, Append Row) com mapeamento automático. Cabeçalhos de A1:G1: `data_hora, categoria, resposta, responder, motivo, mensagem, status`. Credencial OAuth do Google Sheets; a política de dados do Google permanece pendente de revisão manual.
- Código intermediário "Código em JavaScript" monta os campos da linha a partir da saída validada.

Resultados dos primeiros testes com Gemini (casos fictícios de `tests/cases.json`; as novas tentativas foram feitas manualmente, antes da retentativa automática existir):

| Caso | Primeira tentativa | Nova tentativa manual (antes da retentativa automática) | categoria | responder | Linha gravada |
|---|---|---|---|---|---|
| T01 | 503 (falha temporária do Gemini) | 200 | Orçamento | true | Sim (linha 2) |
| T02 | 503 | 200 | Reclamação | true | Sim |
| T03 | 503 | 200 | Dúvida | true | Sim |
| T04 | 503 | 200 | Spam | false | Sim |

Após o ajuste do prompt, T02 e T03 foram retestados com o nó de planilha desativado temporariamente (sem gravar linhas): T02 pede apenas a descrição do problema, sem CPF; T03 faz pergunta neutra, sem citar formas de pagamento. Em seguida, T01 e T04 foram retestados com o nó de planilha desativado: ambos retornaram 200 com categoria e `responder` esperados. O nó foi reativado depois. Os quatro registros da planilha foram mantidos.

Observações:
- Falhas 503 do Gemini ocorreram de forma intermitente. Vale acompanhar cota e limites da chave antes de publicar.
- A retentativa vale para qualquer falha do nó HTTP, não só para 503.
- Ainda não há autenticação por cabeçalho no Webhook (obrigatória antes de uso público), nem política de retenção e acesso à planilha.
- A versão local `workflows/techcasa-triagem.json` ainda é anterior à atual do n8n e precisa ser sincronizada a partir de um export do próprio n8n.
