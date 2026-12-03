<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Painel da Comissão</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sgha.css">
</head>
<body class="page page--app page--commission">
    <header class="app-header">
        <div class="app-header__inner">
            <a class="app-header__brand" href="${ctx}/comissao/painel">SGHA</a>
            <div class="app-header__identity">
            <strong>Servidor:</strong> <c:out value="${requestScope.atuacao.membro.nomeCompleto}" /> |
            <strong>Perfil Ativo:</strong> ${requestScope.atuacao.perfil}
            <c:if test="${requestScope.atuacao.perfil.name() == 'COORDENADOR'}">
                <a href="${ctx}/coordenacao/membros">Gerenciar membros</a>
            </c:if>
            </div>
            <nav class="app-header__links" aria-label="Navegação da conta">
                <a class="button" href="${ctx}/comissao/logout">Sair</a>
            </nav>
        </div>
    </header>

    <main class="page-container">
    <c:if test="${not empty erro}">
        <div class="erro" role="alert"><c:out value="${erro}" /></div>
    </c:if>
    <c:if test="${not empty sucesso}">
        <div class="sucesso" role="status"><c:out value="${sucesso}" /></div>
    </c:if>

    <nav class="abas" aria-label="Seções da comissão">
        <c:if test="${abaFilaDisponivel}">
            <a href="${ctx}/comissao/painel?aba=fila" class="${aba == 'fila' ? 'ativa' : ''}">Fila de análise</a>
        </c:if>
        <c:if test="${abaConsultaDisponivel}">
            <a href="${ctx}/comissao/painel?aba=consulta" class="${aba == 'consulta' ? 'ativa' : ''}">Consulta geral</a>
        </c:if>
        <c:if test="${abaCanceladasDisponivel}">
            <a href="${ctx}/comissao/painel?aba=canceladas" class="${aba == 'canceladas' ? 'ativa' : ''}">Canceladas</a>
        </c:if>
    </nav>

    <c:if test="${aba == 'consulta'}">
        <form class="busca" action="${ctx}/comissao/painel" method="get">
            <input type="hidden" name="aba" value="consulta">
            <input type="text" name="busca" value="<c:out value='${termoBusca}' />" placeholder="Buscar discente por nome ou matrícula">
            <button type="submit">Buscar</button>
            <c:if test="${not empty termoBusca or discenteSelecionado != null}">
                <a class="button secondary" href="${ctx}/comissao/painel?aba=consulta">Limpar</a>
            </c:if>
        </form>
    </c:if>

    <c:if test="${discentes != null}">
        <h2>Discentes encontrados para “<c:out value="${termoBusca}" />”</h2>
        <c:choose>
            <c:when test="${empty discentes}">
                <div class="empty-state"><p>Nenhum discente encontrado.</p></div>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                <table>
                    <thead>
                        <tr><th>Nome</th><th>Matrícula</th><th>Solicitações</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${discentes}" var="d">
                            <tr>
                                <td><c:out value="${d.nomeCompleto}" /></td>
                                <td><c:out value="${d.matricula}" /></td>
                                <td><a href="${ctx}/comissao/painel?aba=consulta&discenteId=${d.id}">Ver solicitações</a></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

    <c:if test="${solicitacoes != null}">
        <h2>
            <c:choose>
                <c:when test="${aba == 'fila'}">Fila de análise</c:when>
                <c:when test="${aba == 'canceladas'}">Solicitações canceladas</c:when>
                <c:when test="${discenteSelecionado != null}">
                    Solicitações de <c:out value="${discenteSelecionado.nomeCompleto}" />
                    (<c:out value="${discenteSelecionado.matricula}" />)
                </c:when>
                <c:otherwise>Todas as solicitações</c:otherwise>
            </c:choose>
        </h2>

        <c:choose>
            <c:when test="${empty solicitacoes}">
                <div class="empty-state"><p>Nenhuma solicitação para exibir.</p></div>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Discente (Matrícula)</th>
                            <th>Documento</th>
                            <th>Categoria</th>
                            <th>Horas (solic. / conc.)</th>
                            <th>Status</th>
                            <th>Ação</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${solicitacoes}" var="s">
                            <tr>
                                <td>${s.id}</td>
                                <td><c:out value="${s.discente.nomeCompleto}" /> (<c:out value="${s.discente.matricula}" />)</td>
                                <td>
                                    <strong><c:out value="${s.nomeDocumento}" /></strong><br>
                                    <small>Obs. aluno: <c:out value="${s.observacaoDiscente}" /></small>
                                    <br><a href="${ctx}/comprovante?id=${s.id}" target="_blank" rel="noopener">Ver comprovante</a>
                                </td>
                                <td>${s.tipoHoras}</td>
                                <td>
                                    ${s.horasSolicitadas}h /
                                    <c:choose>
                                        <c:when test="${s.horasConcedidas != null}">${s.horasConcedidas}h</c:when>
                                        <c:otherwise>-</c:otherwise>
                                    </c:choose>
                                </td>
                                <td><span class="status status--${s.status.name().toLowerCase()}">${s.status}</span></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${aba == 'canceladas'}">
                                            <form class="inline" action="${ctx}/comissao/analise" method="post"
                                                  onsubmit="return confirm('Restaurar esta solicitação ao status anterior?');">
                                                <input type="hidden" name="id" value="${s.id}">
                                                <input type="hidden" name="acao" value="restaurar">
                                                <input type="text" name="motivo" placeholder="Motivo (opcional)">
                                                <button type="submit">Restaurar</button>
                                            </form>
                                            <a href="${ctx}/comissao/analise?id=${s.id}">Ver detalhes</a>
                                        </c:when>
                                        <c:when test="${s.aguardandoParecer and aba == 'fila'}">
                                            <a href="${ctx}/comissao/analise?id=${s.id}">Analisar</a>
                                        </c:when>
                                        <c:otherwise>
                                            <a href="${ctx}/comissao/analise?id=${s.id}">Ver detalhes</a>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>
    </main>
    <footer class="app-footer">
        <p><strong>SGHA</strong>Gestão de horas acadêmicas</p>
        <p>© 2026 SGHA</p>
    </footer>
</body>
</html>
