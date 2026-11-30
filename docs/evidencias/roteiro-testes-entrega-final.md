# Roteiro de testes manuais — Produto Técnico Final

Registro da validação da versão integrada do SGHA, repetida com MySQL 8 conforme a configuração do repositório.

## Ambiente da execução

- Data: 29/11/2026, horário local de Brasília.
- Java 20, Gradle Wrapper 8.14.3, Tomcat 10.1.62 standalone, MySQL Community Server 8.4.13 (pacote oficial 8.4.13.1) e MySQL Connector/J 8.3.0.
- Aplicação publicada como WAR em `http://localhost:8080/sgha/`; o banco `sgha` foi criado pelo script `db/criar-banco.sql`.
- Nenhum dialeto Hibernate foi definido manualmente. O listener conectou ao MySQL, criou as tabelas e cadastrou os seis membros de demonstração.
- Discentes sintéticos: `20261130001` e `20261130002`. Solicitações relevantes: IDs 1, 2 e 4. O rascunho de edição (ID 3) e o de cancelamento (ID 5) foram removidos após os testes. A solicitação ID 4 ficou em `ENVIADA` após testar cancelamento e restauração.
- Evidências: respostas HTTP, conteúdo renderizado, consultas de leitura ao banco e conferência dos arquivos. Não foram feitas capturas de tela. Nenhuma senha foi registrada.

## Cenários

| # | Cenário | Resultado observado no MySQL 8 |
|---|---|---|
| 1 | Login, cadastro automático, login repetido e logout do discente | **Aprovado.** O mesmo cadastro foi reutilizado após reiniciar o Tomcat; logout redirecionou o painel à tela inicial. |
| 2 | Sessão de discente inativa por 2 minutos | **Aprovado.** Após mais de 2 minutos sem requisições, o painel redirecionou para o acesso do discente. |
| 3 | Sessão de comissão inativa por 2 minutos | **Aprovado.** Após mais de 2 minutos sem requisições, o painel redirecionou para o login da comissão. |
| 4 | Login de membro inativo | **Aprovado.** A conta `exmembro` foi recusada. |
| 5 | Criar solicitação com comprovante válido | **Aprovado.** O registro começou em `CRIADA`; o PDF foi salvo fora do WAR e seu caminho ficou associado no MySQL. |
| 5.1 | Acesso ao comprovante por dono, comissão autorizada e perfis sem acesso | **Aprovado.** Dono, comissão da categoria e Secretário receberam o PDF; anônimo e comissão de outra categoria receberam HTTP 403. |
| 6 | Alterar dados e comprovante de solicitação `CRIADA` | **Aprovado.** Título, categoria, horas, observação e arquivo foram alterados. O arquivo anterior foi removido; rascunho e comprovante de teste foram limpos. |
| 7 | Tentar alterar/excluir após envio ou agir sobre solicitação de outro discente | **Aprovado.** Edição e exclusão após envio foram recusadas; o status e os dados permaneceram `ENVIADA`, `Ownership MySQL8`, `ESTAGIO` e 2 horas. Ação com ID de outro discente retornou “Solicitação não encontrada”. |
| 8 | Enviar solicitação e tentar excluí-la depois | **Aprovado.** A solicitação permaneceu `ENVIADA`; a tentativa de exclusão foi recusada. |
| 9 | Acessar o sistema com os cinco perfis | **Aprovado.** Extensão, Complementares, Estágio, Coordenador e Secretário acessaram os painéis. O Secretário pesquisou e consultou sem opção de parecer. |
| 10 | Parecer em categoria alheia e parecer como Secretário | **Aprovado.** As tentativas diretas foram recusadas pelo servidor, sem alterar os dados. |
| 11 | Corrigir nome do documento enquanto aguarda parecer | **Aprovado.** Complementares alterou o nome de uma solicitação `ENVIADA`; a mudança apareceu no banco e no histórico. |
| 12 | Parecer inicial com horas e observações pública e administrativa | **Aprovado.** O estado passou a `AVALIADA`; o discente viu o parecer público, mas não a observação interna. |
| 13 | Aceitar parecer inicial e conferir total de horas | **Aprovado.** A solicitação foi concluída; o painel exibiu 5 horas homologadas nas categorias testadas. |
| 14 | Abrir recurso e receber reavaliação | **Aprovado.** O histórico registrou `RECURSO` e `AVALIADA_APOS_RECURSO`. |
| 15 | Aceitar parecer ou recorrer ao Colegiado | **Aprovado.** Uma solicitação foi concluída por aceite; outra passou a `RECURSO_COLEGIADO`. |
| 16 | Registrar decisão do Colegiado | **Aprovado.** O Coordenador persistiu parecer final e 1 hora concedida; o estado passou a `CONCLUIDO`. |
| 17 | Solicitações semelhantes em comissões diferentes | **Aprovado.** Extensão recebeu alerta de duplicidade para título igual em Complementares e consultou o histórico anterior. |
| 18 | Cancelar e restaurar administrativamente em estados diferentes | **Aprovado.** O Coordenador cancelou/restaurou solicitações em `ENVIADA` e `CRIADA`; ambas voltaram ao estado anterior e ganharam histórico. |
| 19 | Excluir solicitação concluída e consultar histórico | **Aprovado.** A exclusão de `CONCLUIDO` foi recusada. Após reiniciar o Tomcat, o painel ainda mostrou o parecer final e a trilha, e o banco preservou os históricos. |
| 20 | Reiniciar Tomcat e conferir persistência | **Aprovado.** O Tomcat voltou a conectar ao MySQL; IDs 1 e 2 permaneceram `CONCLUIDO`, com 4h e 1h e seus históricos, e ID 4 permaneceu `ENVIADA`. |
| 21 | Build e deploy standalone | **Aprovado.** `gradlew deploy` concluiu; o WAR iniciou, respondeu HTTP 200 e acessou MySQL 8 sem definição manual de dialeto Hibernate. |
| 22 | Validar limite e tipo de arquivo | **Aprovado.** Um PDF acima de 5 MiB e um `.txt` foram recusados sem criar registros no banco. |

## Observações

- Estes resultados substituem, para a validação atual, a execução mais antiga registrada no roteiro da Entrega 3. Aquele arquivo foi mantido como histórico fiel do teste original.
- Os 22 cenários do roteiro foram conferidos nesta rodada com MySQL 8.
- As verificações foram feitas por HTTP e SQL; não houve capturas de tela nesta rodada.
- Tomcat e MySQL foram desligados após a validação.
