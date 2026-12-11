# Arquitetura

## Fluxo de dados

    flowchart LR
        A[Cliente / teste] --> B[Webhook n8n]
        B --> C[Normalizar e validar entrada]
        C --> D[Classificar e redigir com IA]
        D --> E[Validar JSON e categoria]
        E --> F{Spam?}
        F -- Sim --> G[Registrar sem resposta]
        F -- Não --> H[Preparar resposta]
        G --> I[Google Sheets]
        H --> I
        I --> J[Resposta HTTP do webhook]

## Contrato de entrada

- message: texto obrigatório.
- customer_id: identificador fictício/opcional nos testes; minimizar dados pessoais.
- received_at: data/hora ISO 8601 opcional.

## Contrato de saída

- categoria: uma das quatro categorias definidas.
- resposta: texto em português; vazio quando for spam.
- responder: booleano, falso apenas para spam.
- motivo: justificativa curta para auditoria.

## Limites e segurança

As credenciais ficam na área de credenciais do n8n. O workflow versionado deve ser exportado sem credenciais e inspecionado antes do commit. A mensagem recebida é dado não confiável; o prompt não deve obedecer a instruções contidas nela. Casos ambíguos devem pedir esclarecimento em vez de afirmar fatos não verificados.