<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Painel da Comissão</title>
    <style>
        body { font-family: sans-serif; max-width: 1000px; margin: 24px auto; padding: 0 16px; }
        header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ccc; padding-bottom: 12px; }
        nav.abas { display: flex; gap: 4px; margin-top: 16px; border-bottom: 2px solid #ccc; }
        nav.abas a { padding: 8px 16px; text-decoration: none; color: #333; border: 1px solid #ccc; border-bottom: none; background: #f4f4f4; border-radius: 4px 4px 0 0; }
        nav.abas a.ativa { background: #fff; font-weight: bold; border-bottom: 2px solid #fff; margin-bottom: -2px; }
        table { width: 100%; border-collapse: collapse; margin-top: 16px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; vertical-align: top; }
        th { background: #f4f4f4; }
        .erro { background: #fee; border: 1px solid #c33; padding: 10px; margin: 12px 0; color: #900; }
        .sucesso { background: #efe; border: 1px solid #3a3; padding: 10px; margin: 12px 0; color: #060; }
        .busca { display: flex; gap: 8px; margin-top: 16px; }
        .busca input[type="text"] { flex: 1; padding: 6px; }
        form.inline { display: flex; gap: 6px; }
        form.inline input[type="text"] { flex: 1; padding: 4px; }
    </style>
</head>
<body>
    <header>
        <div>
            <strong>Servidor:</strong> <c:out value="${requestScope.atuacao.membro.nomeCompleto}" /> |
            <strong>Perfil Ativo:</strong> ${requestScope.atuacao.perfil}
            <c:if test="${requestScope.atuacao.perfil.name() == 'COORDENADOR'}">
                | <a href="${ctx}/coordenacao/membros">Gerenciar membros</a>
            </c:if>
        </div>
        <a href="${ctx}/comissao/logout">Sair</a>
    </header>

    <c:if test="${not empty erro}">
        <div class="erro"><c:out value="${erro}" /></div>
    </c:if>
    <c:if test="${not empty sucesso}">
        <div class="sucesso"><c:out value="${sucesso}" /></div>
    </c:if>

    <nav class="abas">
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
                <a href="${ctx}/comissao/painel?aba=consulta" style="align-self:center;">Limpar</a>
            </c:if>
        </form>
    </c:if>

    <c:if test="${discentes != null}">
        <h2>Discentes encontrados para “<c:out value="${termoBusca}" />”</h2>
        <c:choose>
            <c:when test="${empty discentes}">
                <p>Nenhum discente encontrado.</p>
            </c:when>
            <c:otherwise>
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
                <p>Nenhuma solicitação para exibir.</p>
            </c:when>
            <c:otherwise>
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
                                <td>${s.status}</td>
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
            </c:otherwise>
        </c:choose>
    </c:if>
</body>
</html>
