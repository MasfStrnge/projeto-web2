# Roteiro de testes manuais — Entrega 3

Este roteiro cobre os fluxos principais de persistência no banco. Use dados fictícios e uma matrícula de teste que ainda não exista.

## Preparação

1. Inicie o MySQL/MariaDB e confirme que o banco `sgha` foi criado conforme o [README](../../README.md).
2. Gere e publique a aplicação no Tomcat seguindo o README.
3. Separe um comprovante fictício em PDF, PNG ou JPEG, com até 5 MB.

## Cenários

| # | Ação | Resultado esperado |
|---|---|---|
| 1 | Entre como discente com nome e matrícula inéditos. Saia e entre novamente com os mesmos dados. | O discente é cadastrado uma vez e o acesso seguinte recupera os dados salvos. |
| 2 | Crie uma solicitação, informe título, categoria e horas, anexe um comprovante válido e salve. | A solicitação aparece como `CRIADA`, com os dados e o caminho do comprovante persistidos. |
| 3 | Tente enviar um arquivo `.txt` ou maior que 5 MB. | O sistema rejeita o arquivo e exibe uma mensagem de validação. |
| 4 | Envie a solicitação criada para análise. | O status muda para `ENVIADA` e aparece na fila da comissão correspondente. |
| 5 | Entre com uma conta de comissão vigente e depois tente entrar com `exmembro` (senha `123`). | A conta vigente acessa o painel; a atuação inativa é recusada. |
| 6 | Registre um parecer para a solicitação enviada. | O status, as horas concedidas, o parecer e o histórico são salvos. |
| 7 | Tente abrir os painéis sem uma sessão autenticada. | O acesso é redirecionado para a tela de login correspondente. |
| 8 | Reinicie o Tomcat, entre novamente e consulte a solicitação e o parecer. | Os dados e o histórico continuam disponíveis após o reinício. |

## Evidências já versionadas

- Comissão: [login vigente](./02-login-comissao-banco.png), [login inativo bloqueado](./03-login-comissao-inativa.png), [fila pendente](./04-painel-comissao-pendente.png), [parecer registrado](./05-painel-comissao-avaliada.png) e [fila sem solicitações já avaliadas](./08-fila-comissao-sem-avaliadas.png).
- Acesso e persistência: [painel sem sessão](./07-painel-sem-sessao.png), [discente após reinício](./06-discente-apos-reinicio.png), [parecer após reinício](./08-parecer-persistido-apos-reinicio.png) e [discente persistido após reinício](./09-discente-persistido-apos-reinicio.png).
- Ainda falta uma captura específica mostrando a criação, o upload válido, o envio da solicitação e a rejeição de arquivo inválido. Capture essas telas ao executar os cenários 2 a 4.

## Situação desta rodada

O roteiro foi organizado, mas os cenários não foram repetidos nesta rodada: o serviço MariaDB local está parado e não foi possível iniciá-lo neste ambiente. Portanto, as capturas existentes são referências da execução anterior; os cenários devem ser marcados como aprovados somente após uma nova execução integrada.
