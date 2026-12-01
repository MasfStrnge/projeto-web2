# Roteiro de testes manuais — entrega final

Use este roteiro na versão integrada, com MySQL 8. Marque cada cenário depois de executar e anote a data, o resultado e qualquer falha. Não registre senhas reais nem dados pessoais de discentes.

## Preparação

- [x] Seguir o README para iniciar o MySQL, publicar o WAR e iniciar o Tomcat.
- [x] Confirmar que a aplicação abriu e que o banco `sgha` está acessível.
- [x] Usar contas e solicitações de teste. Não usar dados reais.
- [x] Para os cenários de comprovante, usar um PDF de teste existente, dentro do limite de 5 MiB.

## Expiração de sessão

- [x] Fazer login como discente e como membro da comissão em sessões separadas; após 125 segundos sem requisições, as rotas protegidas responderam 302 e redirecionaram para o login.

## Gestão de membros — Coordenação

- [x] Entrar como Coordenador e abrir **Gerenciar membros** pelo painel.
- [x] Tentar abrir a rota de gestão sem sessão e com conta sem perfil de Coordenador. O sistema redireciona quem não tem sessão e responde 403 para outro perfil, também em POST.
- [x] Cadastrar um membro com uma primeira atuação válida e confirmar que ele aparece na lista.
- [x] Tentar cadastrar novamente o mesmo nome de usuário. O cadastro duplicado foi recusado sem criar uma segunda conta.
- [x] Adicionar uma atuação com período que não se sobreponha a outra atuação ativa do mesmo membro. A atuação apareceu na lista.
- [x] Adicionar uma atuação com período sobreposto. O sistema recusou a operação e não criou a atuação.
- [x] Encerrar uma atuação em uma data válida e confirmar que o período aparece atualizado.
- [x] Informar uma data de encerramento anterior ao início. O sistema recusou a operação.
- [x] Inativar uma atuação e confirmar que ela não permite mais login com aquele perfil.
- [x] Após encerrar/inativar as atuações do membro de teste, o login foi recusado por falta de mandato vigente.

## Histórico da solicitação

- [x] Abrir o histórico de uma solicitação com mais de um status como discente e conferir status, data, responsável, perfil quando houver atuação e parecer público.
- [x] Confirmar que a observação administrativa não aparece no painel nem no histórico do discente.
- [x] Abrir a mesma solicitação no painel da comissão e confirmar que a observação administrativa está visível para a comissão.
- [x] Encerrar uma atuação que já tenha registros no histórico. Na atuação de teste ID 2, os registros antigos continuaram mostrando `COMISSAO_COMPLEMENTAR`; o estado original da atuação foi restaurado após a conferência.

## Comprovantes e permissões

- [x] Abrir o comprovante como discente dono da solicitação. O arquivo foi exibido como PDF.
- [x] Tentar abrir o comprovante como outro discente. A resposta foi 403.
- [x] Abrir o comprovante como comissão da categoria correspondente, Coordenador e Secretário. O arquivo foi exibido.
- [x] Tentar abrir o comprovante como comissão de outra categoria e sem sessão. O acesso foi negado com 403.
- [x] Informar ID inválido. A rota respondeu 404.
- [x] Confirmar que o arquivo está em `${user.home}/sgha/uploads` e fora do WAR. O caminho não usa o nome enviado pelo navegador; o armazenamento gera um nome aleatório.
- [x] Alterar temporariamente o caminho de teste no banco para um arquivo externo. A rota respondeu 404; o caminho original foi restaurado.

## Fluxos do sistema e persistência

- [x] Criar, editar e excluir um rascunho `CRIADA`; tentativas de editar e excluir uma solicitação enviada/concluída foram bloqueadas sem alterar o registro.
- [x] Cancelar pelo discente um rascunho `CRIADA` com justificativa; a solicitação permaneceu registrada como `CANCELADA` e o histórico preservou o motivo.
- [x] Enviar a solicitação com comprovante válido e confirmar o status `ENVIADA` na fila correspondente.
- [x] Registrar parecer inicial, aceitar e confirmar `CONCLUIDO`; totais do discente de teste: 6 horas de Extensão, 2 de Complementares e 8 no total.
- [x] Abrir recurso de primeira instância após indeferimento, registrar reavaliação favorável e conferir o histórico.
- [x] Abrir recurso ao Colegiado e registrar a decisão final como Coordenador; a solicitação concluiu com 1 hora concedida.
- [x] Corrigir o nome do documento de uma solicitação `ENVIADA` como Coordenador. A alteração e o responsável ficaram no histórico, e o discente passou a ver o novo nome.
- [x] Cancelar pelo discente uma solicitação enviada, informando justificativa; o status passou a `CANCELADA` e o motivo apareceu no histórico.
- [x] Tentar registrar parecer com perfil de outra categoria e com a Secretaria. Ambas as ações foram negadas sem alterar o status.
- [x] Conferir o alerta de duplicidade antes do parecer: a análise mostra solicitações semelhantes, horas concedidas e parecer anterior; a decisão continua sendo da comissão, sem bloqueio automático.
- [x] Entrar como Secretaria, buscar discentes pelo nome e pela matrícula e abrir a consulta geral. A Secretaria visualizou solicitações de categorias e status diferentes, inclusive canceladas, e os detalhes sem controles de decisão.
- [x] Confirmar que o Coordenador registra parecer normal em categoria fora da comissão específica: solicitação sintética de `EXTENSAO` recebeu 1 hora e passou a `AVALIADA`; o histórico registrou o perfil `COORDENADOR`.
- [x] Cancelar administrativamente uma solicitação e restaurá-la ao status anterior `ENVIADA`.
- [x] Enviar arquivo de 5.242.881 bytes (um byte acima de 5 MiB) e extensão `.txt`. Ambos foram recusados sem criar solicitação.
- [x] Reiniciar o Tomcat e confirmar que solicitações, horas e históricos continuam no banco e que os comprovantes continuam acessíveis ao discente dono e à comissão autorizada.

## Registro da execução

- Data: 01/12/2026.
- Branch/commit testado: `feat/gestao-membros-entrega-final` (`35dd9e9`).
- Versões: Java 20.0.2, Tomcat 10.1.62 e MySQL Community Server 8.4.13.
- Cenários com falha e observações: nenhum fluxo funcional falhou após publicar o WAR atual. O Tomcat inicialmente servia um WAR antigo (404 em `/comissao/analise`); o redeploy resolveu.
- Evidências salvas em `docs/evidencias/`: resultados HTTP e consultas ao banco registrados neste roteiro. Capturas dos retestes posteriores estão listadas abaixo.

## Execução desta branch

- Data: 30/11/2026.
- Ambiente: Java 20, Gradle Wrapper 8.14.3, Tomcat 10.1.62 e MySQL Community Server 8.4.13.
- `gradlew war` e `gradlew deploy`: concluídos com sucesso.
- Os cenários marcados acima foram executados na branch `feat/gestao-membros-entrega-final`. O membro temporário foi removido e os valores de teste alterados na solicitação foram restaurados.
- Os demais fluxos do discente e da comissão continuam no checklist para conferência da versão integrada; não foram considerados aprovados nesta rodada.

## Execução da conferência integrada — 01/12/2026

- Ambiente: Java 20.0.2, Gradle Wrapper 8.14.3, Tomcat 10.1.62 e MySQL Community Server 8.4.13.
- Branch/commit: `feat/gestao-membros-entrega-final` (`35dd9e9`). O WAR atual foi publicado com `gradlew.bat deploy`; o Tomcat iniciou com conexão ao MySQL.
- Rascunho ID 6: criado com PDF válido, editado e excluído. As tentativas de editar e excluir após envio foram recusadas, sem alterar a solicitação.
- Solicitação ID 7: enviada, avaliada com 2 horas e aceita. Terminou em `CONCLUIDO`; a observação administrativa ficou visível à comissão e oculta ao discente.
- Solicitação ID 8: o parecer inicial de 0 hora foi seguido por recurso, reavaliação com 2 horas, recurso ao Colegiado e decisão final do Coordenador com 1 hora. Terminou em `CONCLUIDO`; o alerta apontou a solicitação semelhante ID 2.
- Permissões: comissão de outra categoria e Secretaria não conseguiram registrar parecer; o status permaneceu inalterado.
- Cancelamento/restauração: solicitação ID 4 foi cancelada administrativamente e restaurada ao status anterior `ENVIADA`; o histórico de auditoria registrou as duas mudanças.
- Upload: `.txt` e 5.242.881 bytes foram recusados; nenhuma solicitação foi criada para essas tentativas.
- Reinício: antes/depois do Tomcat, IDs 4, 7 e 8 mantiveram status, horas e histórico. Após o reinício, o painel do discente listou os novos testes e os comprovantes das solicitações autorizadas responderam `200 application/pdf`.
- Caso da Pessoa 3 (histórico de perfil): encerrei a atuação de teste ID 2 até 01/12/2026. Seus cinco registros de histórico continuaram referenciando o perfil `COMISSAO_COMPLEMENTAR`; em seguida, restaurei os valores originais da atuação (`sem data final`, ativa).
- Estado dos dados de teste: as solicitações de teste IDs 7 e 8 foram mantidas para evidenciar os fluxos concluídos; o rascunho ID 6 foi removido e a solicitação ID 4 e a atuação ID 2 foram restauradas aos estados anteriores. As tentativas de upload inválido não criaram registros.
- Evidências desta rodada: respostas HTTP e consultas ao banco. As capturas de tela dos retestes posteriores estão listadas abaixo.

## Reteste complementar — 01/12/2026

Os ajustes de conta e fila foram verificados contra o MySQL 8.4.13 com dados sintéticos, removidos ao final:

- [x] A expiração do último mandato persistiu a conta como inativa e recusou novo login.
- [x] Uma sessão com atuação expirada foi invalidada e redirecionada ao login; o estado da conta também foi atualizado.
- [x] Uma atuação futura reativou a mesma conta, mas não permitiu login antes do início.
- [x] Inativar a atuação futura voltou a inativar a conta; atribuir uma nova atuação vigente reativou a conta existente e permitiu login.
- [x] A fila da comissão mostrou `ENVIADA` e `RECURSO`, excluiu estados já decididos e não exibiu `RECURSO_COLEGIADO`.
- [x] A fila do Coordenador incluiu `RECURSO_COLEGIADO` e categorias diferentes; a Secretaria não recebeu fila de análise.
- [x] No Tomcat 10.1.62 com o WAR atualizado, o Coordenador cadastrou/inativou o membro temporário; a sessão já aberta foi redirecionada ao login, e a mesma conta voltou a entrar após receber nova atuação.
- Validação executada com MySQL real, operações DAO e HTTP no Tomcat. `gradlew.bat deploy` concluiu; o login do Coordenador e o painel responderam `200`. As contas e solicitações sintéticas foram removidas.

## Reteste dos cenários pendentes — 01/12/2026

- Ambiente: Java 20.0.2, Tomcat 10.1.62 e MySQL Community Server 8.4.13. O WAR foi reconstruído e publicado; o WAR publicado e o gerado têm o mesmo SHA-256, e `/sgha/` respondeu `200`.
- Timeout: após login separado como discente e Coordenador, aguardei 125 segundos sem requisições. A rota do discente redirecionou para `/index.jsp?expirada=1`; a rota da comissão redirecionou para `/comissao/login`.
- Correção de nome: solicitação sintética ID 17, ainda `ENVIADA`, teve o nome corrigido pelo Coordenador. A página do discente mostrou o novo nome e o histórico registrou a mudança.
- Cancelamento pelo discente: solicitação sintética ID 18 foi enviada e cancelada pelo próprio discente com justificativa; a página exibiu `CANCELADA` e o motivo no histórico.
- Cancelamento de rascunho: solicitação sintética ID 19 foi cancelada na tela enquanto estava em `CRIADA`; não foi excluída fisicamente e o motivo ficou no histórico.
- As solicitações sintéticas 17, 18 e 19 e seus comprovantes permaneceram no ambiente durante os retestes; após salvar as capturas, esses registros foram removidos junto com o teste de duplicidade ID 20.
- Capturas de tela: [cancelamento pelo discente](./11-cancelamento-discente.png), [correção do nome do documento](./12-correcao-nome-documento.png), [expiração da sessão da comissão](./13-expiracao-sessao-comissao.png), [expiração da sessão do discente](./14-expiracao-sessao-discente.png), [formulário de cancelamento do rascunho](./15-cancelar-rascunho.png) e [rascunho cancelado com motivo no histórico](./16-rascunho-cancelado.png).

## Evidências adicionais: consulta, permissões e duplicidade — 01/12/2026

- Como `SECRETARIO`, pesquisei o discente de teste tanto pela matrícula quanto pelo nome. A consulta retornou o discente correto e listou seus pedidos, incluindo estados `CANCELADA` e `AVALIADA`.
- Abri os detalhes da solicitação ID 17 como Secretaria: foram exibidos horas concedidas, parecer público, observação administrativa e histórico; não foram oferecidos controles para emitir parecer.
- Como `COORDENADOR`, confirmei o parecer de 1 hora em uma solicitação de `EXTENSAO`, categoria fora de uma comissão específica. O status ficou `AVALIADA` e o histórico registra o responsável e o perfil da época.
- Para testar a duplicidade entre categorias, enviei a solicitação sintética ID 20 em `COMPLEMENTAR`, com nome semelhante ao da solicitação ID 17 em `EXTENSAO`. A comissão de Complementares recebeu o alerta, que exibiu a categoria, o status, as horas solicitadas/concedidas, o parecer público anterior e o histórico da ID 17. O fluxo permite revisão humana e não bloqueia automaticamente o parecer.
- Capturas: [busca da Secretaria por matrícula](./17-secretaria-busca-matricula.png), [busca da Secretaria por nome](./18-secretaria-busca-nome.png), [detalhes e pareceres na consulta da Secretaria](./19-secretaria-consulta-pareceres.png), [lista de solicitações da Secretaria](./20-secretaria-lista-solicitacoes.png), [alerta de duplicidade com parecer e histórico anteriores](./21-alerta-duplicidade-parecer-historico.png) e [parecer do Coordenador em categoria alheia](./22-coordenador-parecer-categoria-alheia.png).
- As solicitações e comprovantes sintéticos usados para esta conferência foram removidos do banco e do diretório de uploads após salvar as capturas.
