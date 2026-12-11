$ErrorActionPreference = 'Stop'
$url = 'http://localhost:5678/webhook-test/techcasa/triage'
$casos = @{
  'T01' = 'Olá, gostaria de um orçamento para 15 cadeiras gamer com entrega em Campinas. Qual o prazo e o valor?'
  'T02' = 'Comprei um notebook há 3 dias e a tela já veio com defeito. Quero meu dinheiro de volta HOJE, isso é um absurdo!'
  'T03' = 'Vocês aceitam pagamento em 10x no cartão? E o frete é grátis acima de qual valor?'
  'T04' = 'GANHE R$ 5.000 POR DIA SEM SAIR DE CASA!!! clique aqui: bit.ly/xxxx'
}
Write-Host 'Antes de cada caso, clique em Executar no n8n. Depois digite o código aqui.' -ForegroundColor Yellow
while ($true) {
  $op = (Read-Host 'Digite T01, T02, T03 ou T04 (SAIR para encerrar)').Trim().ToUpper()
  if ($op -eq 'SAIR') { break }
  if (-not $casos.ContainsKey($op)) { Write-Host 'Caso inválido.' -ForegroundColor Red; continue }
  $body = [System.Text.Encoding]::UTF8.GetBytes((@{ message = $casos[$op] } | ConvertTo-Json -Compress))
  try {
    $resp = Invoke-WebRequest -Uri $url -Method Post -ContentType 'application/json; charset=utf-8' -Body $body -UseBasicParsing
    Write-Host "Status $($resp.StatusCode)" -ForegroundColor Green
    Write-Host ([System.Text.Encoding]::UTF8.GetString($resp.RawContentStream.ToArray()))
  } catch {
    Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Confira se clicou em Executar no n8n antes deste caso.'
  }
}
