<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Painel da Comissão</title>
    <style>
        body { font-family: sans-serif; max-width: 1100px; margin: 24px auto; padding: 0 16px; }
        header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ccc; padding-bottom: 12px; }
        table { width: 100%; border-collapse: collapse; margin-top: 16px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; vertical-align: top; }
        th { background: #f4f4f4; }
        .erro { background: #fee; border: 1px solid #c33; padding: 10px; margin: 12px 0; color: #900; }
        .alerta { background: #fff4d6; border: 1px solid #d99a00; padding: 10px; margin: 8px 0; }
        input, textarea { max-width: 100%; box-sizing: border-box; margin: 3px 0; }
        .parecer-form input[type="text"], .parecer-form input[type="number"], .parecer-form textarea { width: 100%; }
        details { margin: 6px 0; }
        small { line-height: 1.5; }
    </style>
</head>
<body>
    <header>
        <div>
            <strong>Servidor:</strong> <c:out value="${requestScope.atuacao.membro.nomeCompleto}" /> |
            <strong>Perfil ativo:</strong> ${requestScope.atuacao.perfil}
        </div>
        <a href="${pageContext.request.contextPath}/comissao/logout">Sair</a>
    </header>

    <c:if test="${not empty erro}">
        <div class="erro"><c:out value="${erro}" /></div>
    </c:if>

    <c:if test="${requestScope.atuacao.perfil.name() == 'SECRETARIO'}">
        <form action="${pageContext.request.contextPath}/comissao/painel" method="get">
            <label for="busca">Pesquisar discente por nome ou matrícula</label>
            <input id="busca" type="search" name="busca" value="${fn:escapeXml(requestScope.busca)}" required>
            <button type="submit">Pesquisar</button>
            <a href="${pageContext.request.contextPath}/comissao/painel">Limpar</a>
        </form>
    </c:if>

    <h2>Solicitações</h2>
    <c:choose>
        <c:when test="${empty requestScope.solicitacoes}">
            <p>Nenhuma solicitação encontrada para este perfil.</p>
        </c:when>
        <c:otherwise>
            <table>
                <thead>
                    <tr>
                        <th>ID / Discente</th>
                        <th>Documento e observações</th>
                        <th>Categoria / horas</th>
                        <th>Status e histórico</th>
                        <th>Ações e parecer</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${requestScope.solicitacoes}" var="s">
                        <tr>
                            <td>${s.id}<br><c:out value="${s.discente.nomeCompleto}" />
                                (<c:out value="${s.discente.matricula}" />)</td>
                            <td>
                                <strong><c:out value="${s.nomeDocumento}" /></strong><br>
                                <a href="${pageContext.request.contextPath}/comprovante?id=${s.id}" target="_blank" rel="noopener">Abrir comprovante</a><br>
                                <small>Observação do discente: <c:out value="${s.observacaoDiscente}" /></small>
                                <c:if test="${not empty requestScope.duplicidadesPorId[s.id]}">
                                    <div class="alerta">
                                        <strong>Possível duplicidade para conferência:</strong>
                                        <c:forEach items="${requestScope.duplicidadesPorId[s.id]}" var="duplicada">
                                            <div>
                                                <c:out value="${duplicada.nomeDocumento}" /> — ${duplicada.tipoHoras}, ${duplicada.status}
                                                <c:if test="${not empty duplicada.observacaoParecerPublico}">
                                                    <br>Parecer anterior: <c:out value="${duplicada.observacaoParecerPublico}" />
                                                </c:if>
                                            <details>
                                                <summary>Histórico da solicitação semelhante (${fn:length(duplicada.historicos)} registros)</summary>
                                                <c:forEach items="${duplicada.historicos}" var="historicoAnterior">
                                                    <p><small>${historicoAnterior.dataRegistro} — ${historicoAnterior.status}<br>
                                                        <c:out value="${historicoAnterior.observacaoOuParecer}" /><br>
                                                        <c:if test="${not empty historicoAnterior.observacaoAdministrativa}">
                                                            Admin: <c:out value="${historicoAnterior.observacaoAdministrativa}" /><br>
                                                        </c:if>
                                                        <c:if test="${not empty historicoAnterior.alteradoPor}">Responsável: <c:out value="${historicoAnterior.alteradoPor}" /></c:if>
                                                    </small></p>
                                                </c:forEach>
                                            </details>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:if>
                                <c:if test="${s.status.name() == 'ENVIADA' || s.status.name() == 'RECURSO' || s.status.name() == 'RECURSO_COLEGIADO'}">
                                    <c:if test="${requestScope.atuacao.perfil.name() != 'SECRETARIO'}">
                                        <details>
                                            <summary>Corrigir nome do documento</summary>
                                            <form action="${pageContext.request.contextPath}/comissao/painel" method="post">
                                                <input type="hidden" name="acao" value="corrigir-nome">
                                                <input type="hidden" name="idSolicitacao" value="${s.id}">
                                                <input type="text" name="nomeDocumento" value="${fn:escapeXml(s.nomeDocumento)}" required>
                                                <button type="submit">Salvar nome</button>
                                            </form>
                                        </details>
                                    </c:if>
                                </c:if>
                            </td>
                            <td>${s.tipoHoras}<br>${s.horasSolicitadas}h solicitadas
                                <c:if test="${not empty s.horasConcedidas}"><br>${s.horasConcedidas}h concedidas</c:if>
                            </td>
                            <td>
                                <strong>${s.status}</strong>
                                <c:if test="${not empty s.observacaoParecerPublico}">
                                    <br><strong>Parecer:</strong> <c:out value="${s.observacaoParecerPublico}" />
                                </c:if>
                                <c:if test="${not empty s.observacaoAdministrativa}">
                                    <br><strong>Observação administrativa:</strong> <c:out value="${s.observacaoAdministrativa}" />
                                </c:if>
                                <details>
                                    <summary>Trilha de auditoria (${fn:length(s.historicos)} registros)</summary>
                                    <c:forEach items="${s.historicos}" var="historico">
                                        <p><small>${historico.dataRegistro} — ${historico.status}<br>
                                            <c:out value="${historico.observacaoOuParecer}" /><br>
                                            <c:if test="${not empty historico.observacaoAdministrativa}">
                                                Admin: <c:out value="${historico.observacaoAdministrativa}" /><br>
                                            </c:if>
                                            <c:if test="${not empty historico.alteradoPor}">Responsável: <c:out value="${historico.alteradoPor}" /></c:if>
                                        </small></p>
                                    </c:forEach>
                                </details>
                            </td>
                            <td>
                                <c:if test="${requestScope.atuacao.perfil.name() != 'SECRETARIO' && (s.status.name() == 'ENVIADA' || s.status.name() == 'RECURSO')}">
                                    <form class="parecer-form" action="${pageContext.request.contextPath}/comissao/painel" method="post">
                                        <input type="hidden" name="acao" value="parecer">
                                        <input type="hidden" name="idSolicitacao" value="${s.id}">
                                        <label>Horas concedidas</label>
                                        <input type="number" name="horasConcedidas" min="0" max="${s.horasSolicitadas}" required>
                                        <label>Parecer público</label>
                                        <textarea name="parecerPublico" rows="2" required></textarea>
                                        <label>Observação administrativa</label>
                                        <textarea name="observacaoAdministrativa" rows="2"></textarea>
                                        <button type="submit">Registrar parecer</button>
                                    </form>
                                </c:if>
                                <c:if test="${requestScope.atuacao.perfil.name() == 'COORDENADOR' && s.status.name() == 'RECURSO_COLEGIADO'}">
                                    <form class="parecer-form" action="${pageContext.request.contextPath}/comissao/painel" method="post">
                                        <input type="hidden" name="acao" value="parecer-colegiado">
                                        <input type="hidden" name="idSolicitacao" value="${s.id}">
                                        <label>Horas concedidas</label>
                                        <input type="number" name="horasConcedidas" min="0" max="${s.horasSolicitadas}" required>
                                        <label>Parecer do Colegiado</label>
                                        <textarea name="parecerPublico" rows="2" required></textarea>
                                        <label>Observação administrativa</label>
                                        <textarea name="observacaoAdministrativa" rows="2"></textarea>
                                        <button type="submit">Registrar decisão final</button>
                                    </form>
                                </c:if>
                                <c:if test="${requestScope.atuacao.perfil.name() == 'COORDENADOR'}">
                                    <c:if test="${s.status.name() != 'CANCELADA'}">
                                        <form action="${pageContext.request.contextPath}/comissao/painel" method="post">
                                            <input type="hidden" name="acao" value="cancelar-admin">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <input type="text" name="motivo" placeholder="Motivo do cancelamento" required>
                                            <button type="submit">Cancelar administrativamente</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${s.status.name() == 'CANCELADA'}">
                                        <form action="${pageContext.request.contextPath}/comissao/painel" method="post">
                                            <input type="hidden" name="acao" value="restaurar">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <input type="text" name="motivo" placeholder="Motivo da restauração (opcional)">
                                            <button type="submit">Restaurar status anterior</button>
                                        </form>
                                    </c:if>
                                </c:if>
                                <c:if test="${requestScope.atuacao.perfil.name() == 'SECRETARIO'}">Consulta</c:if>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</body>
</html>
