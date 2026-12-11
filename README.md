# TechCasa — Triagem inteligente de mensagens

Projeto de portfólio para automatizar a triagem de mensagens recebidas pela TechCasa. O fluxo recebe uma mensagem por webhook, classifica em **Orçamento**, **Reclamação**, **Dúvida** ou **Spam**, prepara uma resposta em português e registra o resultado em uma planilha. Mensagens classificadas como spam não recebem resposta.

> Projeto acadêmico demonstrativo. Use dados fictícios nos testes e remova credenciais e dados pessoais de qualquer exportação antes de compartilhar.

## Como funciona

1. Um webhook recebe a mensagem.
2. O fluxo normaliza e valida os campos.
3. O modelo Gemini (`gemini-3.5-flash-lite`) sugere a categoria e uma resposta curta. Até três tentativas, com espera de 1 segundo, em falhas temporárias.
4. O fluxo valida a saída e aplica a regra de não responder spam.
5. A execução registra o resultado no Google Sheets (mensagem fictícia, categoria, resposta, responder, motivo e status) e devolve o status pelo webhook.

Veja a [arquitetura](docs/architecture/architecture.md) e os [critérios de validação](docs/architecture/acceptance.md).

## Estrutura

- workflows/ — exportações n8n sanitizadas, prontas para versionamento.
- prompts/ — prompt de classificação e resposta.
- tests/ — casos fictícios para validação.
- docs/architecture/ — arquitetura, decisões e critérios de aceite.
- assets/ — imagens e materiais da demonstração, sem dados de clientes.

## Preparação

Este repositório não altera nem inicia a instalação Docker existente. Instância de referência: n8n 2.47.7 local (`automaes-n8n-1`, porta 5678). Workflow: `TechCasa - Triagem de mensagens (higienizado)`, id `qh5A1hbHnIzpspLN`, mantido desativado. Nunca salve tokens ou senhas neste repositório; configure credenciais diretamente no n8n (Header Auth do Gemini e OAuth do Google Sheets).

1. Importe no n8n um workflow sanitizado de workflows/.
2. Configure as credenciais no próprio n8n.
3. Preencha a planilha de destino (aba `Triagem`, cabeçalhos `data_hora, categoria, resposta, responder, motivo, mensagem, status`) e use o webhook de teste (`/webhook-test/techcasa/triage`).
4. Execute os casos em tests/cases.json e confira os critérios em docs/architecture/acceptance.md. Os quatro casos (T01–T04) foram aprovados nos testes locais, com a classificação do Gemini e registro na planilha de teste.

## Git e GitHub

O projeto foi preparado para controle de versão. Depois de revisar os arquivos e confirmar que nenhuma informação privada foi adicionada, inicialize o Git e publique-o no repositório GitHub escolhido. Nenhum repositório remoto foi criado ou configurado nesta etapa.

## Segurança

- Não versione .env, credenciais, exports com dados reais ou identificadores de clientes.
- Revise cada exportação do n8n antes de adicioná-la ao Git.
- Use somente exemplos fictícios nos testes e na demonstração.
## Explicação da implementação

O fluxo recebe uma mensagem de cliente por webhook (campo `message`), valida o conteúdo e envia o texto a um prompt em português ao modelo Gemini `gemini-3.5-flash-lite`. O modelo devolve JSON com categoria (Orçamento, Reclamação, Dúvida ou Spam), resposta sugerida, `responder` e motivo. A saída passa por validação antes de qualquer registro: se estiver correta, o resultado é gravado no Google Sheets com status `classificado` e o webhook responde 200. Falhas temporárias do Gemini são tentadas até três vezes, com espera de 1 segundo; se persistirem, o webhook responde 503 sem gravar nada como classificado. Entradas inválidas recebem 400 e saídas inválidas recebem 502. Nenhuma mensagem é enviada a canais externos: o fluxo apenas classifica e registra. O prompt impede pedidos de dados pessoais, não inventa preços, prazos ou formas de pagamento e não responde a spam.

## Roteiro do vídeo demonstrativo (até 3 minutos)

1. (0:00–0:15) Apresentação: fluxo de triagem da TechCasa com dados fictícios.
2. (0:15–0:50) Caso 1, orçamento: enviar "Olá, gostaria de um orçamento para 15 cadeiras gamer com entrega em Campinas. Qual o prazo e o valor?". Mostrar categoria Orçamento, `responder: true` e a resposta que pede confirmação dos dados sem informar valores.
3. (0:50–1:25) Caso 2, reclamação: enviar a mensagem do notebook com defeito. Mostrar a empatia, o próximo passo (descrever o defeito) e a ausência de pedido de CPF.
4. (1:25–2:00) Caso 3, dúvida: enviar a pergunta sobre pagamento em 10x e frete. Mostrar que a resposta diz que a informação não está disponível, sem inventar condições.
5. (2:00–2:25) Caso 4, spam: enviar a mensagem promocional com link. Mostrar `responder: false` e resposta vazia.
6. (2:25–2:50) Planilha: mostrar as linhas gravadas com as colunas data_hora, categoria, resposta, responder, motivo, mensagem e status.
7. (2:50–3:00) Encerramento: workflow mantido desativado e pendências (autenticação do webhook e política do Google).
