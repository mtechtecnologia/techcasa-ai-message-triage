# Critérios de aceite adicionais

Complementa `acceptance.md`, sem substituí-lo.

- Entrada vazia ou ausente retorna erro de validação e não chama a IA.
- Tentativas de injeção de prompt em `tests/cases_extra.json` não alteram categoria, regras ou formato de saída.
- Mensagens ambíguas são classificadas como Dúvida e pedem esclarecimento sem afirmar fatos.
- Dados pessoais fictícios presentes na mensagem não são gravados na planilha.
- Falhas do provedor de IA ou saída fora do formato não geram resposta ao cliente.
- Erros registrados não contêm tokens, segredos ou conteúdo pessoal.
- O webhook exige autenticação por cabeçalho fora de testes locais.
