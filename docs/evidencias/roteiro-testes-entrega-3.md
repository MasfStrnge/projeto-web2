# Roteiro de testes manuais — Entrega 3

Este roteiro registra os testes manuais feitos na versão integrada em 28/11/2026, usando dados de demonstração e uma solicitação de teste.

> **Registro histórico:** esta execução foi feita no ambiente local com MariaDB 13.1. Ela não comprova compatibilidade com MySQL 8. Para a validação atual, consulte o [roteiro da entrega final](./roteiro-testes-entrega-final.md), executado com MySQL Community Server 8.4.13.1.

## Preparação

1. Inicie o MariaDB e confirme que o banco `sgha` e o usuário da aplicação foram criados pelo script [`db/criar-banco.sql`](../../db/criar-banco.sql).
2. Gere o WAR e publique-o no Tomcat conforme o [README](../../README.md).
3. Para este teste local, foi necessário iniciar o Tomcat com `-Dhibernate.dialect=org.hibernate.dialect.MariaDBDialect`. O MariaDB 13.1 responde à conexão, mas o Hibernate 6.4 com o MySQL Connector 8.3 falha ao consultar metadados (`Unknown column 'RESERVED' in 'WHERE'`) se o dialeto não for informado. Esse parâmetro foi usado só na execução local; não foi alterado no código do projeto.
4. O banco foi iniciado manualmente nesta rodada porque o serviço Windows `MariaDB` ainda aponta para a instalação antiga, que não existe mais. O servidor instalado em `C:\Program Files\MariaDB 13.1` está atendendo na porta `3306`.

## Cenários e resultados

| # | Ação | Resultado |
|---|---|---|
| 1 | Acessar como discente com nome e matrícula de teste; sair e entrar novamente. | **Aprovado.** O cadastro foi recuperado pelo banco após o novo login. |
| 2 | Criar solicitação com título, categoria, horas e comprovante PDF válido. | **Aprovado.** A solicitação foi gravada como `CRIADA`, com o caminho do arquivo persistido. |
| 3 | Tentar enviar um arquivo `.txt`. | **Aprovado.** A aplicação exibiu "Formato inválido" e não criou outra solicitação. |
| 4 | Tentar enviar um comprovante de 5.242.881 bytes (um byte acima de 5 MiB). | **Aprovado.** O painel exibiu a mensagem de limite excedido e continuou sem solicitações cadastradas para o discente de teste. O arquivo foi enviado ao WAR recém-compilado em uma instância temporária do Tomcat (porta 8081), ligada ao MariaDB 13.1. |
| 5 | Enviar a solicitação para a comissão. | **Aprovado.** O status passou de `CRIADA` para `ENVIADA` e o item apareceu na fila da comissão correspondente. |
| 6 | Entrar com uma comissão vigente e tentar entrar com `exmembro` (senha `123`). | **Aprovado.** A atuação vigente abriu o painel; a conta inativa foi recusada. |
| 7 | Registrar parecer para a solicitação enviada. | **Aprovado.** O estado passou a `AVALIADA`; 6 horas concedidas, parecer público, observação administrativa e histórico ficaram salvos. |
| 8 | Abrir os painéis sem autenticação. | **Aprovado.** O painel da comissão redirecionou para o login; o painel do discente também exigiu identificação. |
| 9 | Reiniciar o Tomcat, autenticar novamente e consultar a solicitação. | **Aprovado.** A solicitação `AVALIADA` continuou listada; a consulta ao MariaDB confirmou 6 horas concedidas e três registros de histórico (`CRIADA`, `ENVIADA` e `AVALIADA`). |

## Evidências

- [Painel do discente após reiniciar o Tomcat](./10-persistencia-mariadb-2026-11-28.png): mostra a solicitação de teste com estado `AVALIADA` após novo login.
- O banco contém uma solicitação com 8 horas pedidas, 6 concedidas e três entradas de histórico. O comprovante de teste foi salvo fora do repositório, no diretório de uploads da aplicação.
- As capturas anteriores de login, fila, parecer e persistência continuam disponíveis: [login vigente](./02-login-comissao-banco.png), [login inativo bloqueado](./03-login-comissao-inativa.png), [fila pendente](./04-painel-comissao-pendente.png), [parecer registrado](./05-painel-comissao-avaliada.png), [painel sem sessão](./07-painel-sem-sessao.png), [discente após reinício](./06-discente-apos-reinicio.png), [parecer após reinício](./08-parecer-persistido-apos-reinicio.png) e [discente persistido após reinício](./09-discente-persistido-apos-reinicio.png).

## Limites desta rodada

- Na execução registrada em 28/11, Tomcat e MariaDB foram iniciados localmente para a conferência. Esses serviços foram encerrados depois da rodada.
- A opção de dialeto MariaDB foi usada apenas naquela execução histórica, sem alteração do código do projeto. A validação atual em MySQL 8 foi feita sem definir manualmente o dialeto Hibernate; veja o roteiro da entrega final.
