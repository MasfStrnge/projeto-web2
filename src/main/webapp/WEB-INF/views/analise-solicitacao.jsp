<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Análise da Solicitação ${solicitacao.id}</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="${ctx}/css/sgha.css">
</head>
<body class="page page--app page--analysis">
    <header class="app-header">
        <div class="app-header__inner">
            <a class="app-header__brand" href="${ctx}/comissao/painel">SGHA</a>
            <div class="app-header__identity">
            <strong>Servidor:</strong> <c:out value="${requestScope.atuacao.membro.nomeCompleto}" /> |
            <strong>Perfil Ativo:</strong> ${requestScope.atuacao.perfil}
            </div>
            <nav class="app-header__links" aria-label="Navegação da conta">
                <a class="button" href="${ctx}/comissao/logout">Sair</a>
            </nav>
        </div>
    </header>

    <main class="page-container">
    <p><a href="${ctx}/comissao/painel">&larr; Voltar ao painel</a></p>

    <c:if test="${not empty erro}">
        <div class="erro" role="alert"><c:out value="${erro}" /></div>
    </c:if>
    <c:if test="${not empty sucesso}">
        <div class="sucesso" role="status"><c:out value="${sucesso}" /></div>
    </c:if>

    <h2>Solicitação #${solicitacao.id}</h2>
    <div class="table-wrap">
    <table class="detalhes">
        <tr><th>Status</th><td><span class="status status--${solicitacao.status.name().toLowerCase()}">${solicitacao.status}</span></td></tr>
        <tr><th>Discente</th><td><c:out value="${solicitacao.discente.nomeCompleto}" /> (<c:out value="${solicitacao.discente.matricula}" />)</td></tr>
        <tr>
            <th>Documento</th>
            <td>
                <c:out value="${solicitacao.nomeDocumento}" />
                <br><a href="${ctx}/comprovante?id=${solicitacao.id}" target="_blank" rel="noopener">Baixar comprovante</a>
            </td>
        </tr>
        <tr><th>Comissão destino</th><td><c:out value="${solicitacao.tipoHoras.descricao}" /></td></tr>
        <tr><th>Horas solicitadas</th><td>${solicitacao.horasSolicitadas}h</td></tr>
        <tr>
            <th>Horas concedidas</th>
            <td>
                <c:choose>
                    <c:when test="${solicitacao.horasConcedidas != null}">${solicitacao.horasConcedidas}h</c:when>
                    <c:otherwise>Ainda não definidas</c:otherwise>
                </c:choose>
            </td>
        </tr>
        <tr><th>Observação do aluno</th><td><c:out value="${solicitacao.observacaoDiscente}" /></td></tr>
        <tr><th>Parecer público atual</th><td><c:out value="${solicitacao.observacaoParecerPublico}" /></td></tr>
        <tr><th>Observação administrativa (privada)</th><td><c:out value="${solicitacao.observacaoAdministrativa}" /></td></tr>
    </table>
    </div>

    <%-- Alerta de duplicidade: aparece antes dos formulários de parecer --%>
    <c:if test="${not empty duplicidades}">
        <div class="aviso" role="status">
            <strong>Atenção: possível duplicidade.</strong>
            O mesmo discente tem outra(s) solicitação(ões) com documento semelhante, inclusive em outras comissões.
            Confira antes de emitir o parecer, para não contar as mesmas horas duas vezes.
            <ul>
                <c:forEach items="${duplicidades}" var="d">
                    <li>
                        <strong>#${d.id}</strong> &mdash; <c:out value="${d.nomeDocumento}" />
                        (<c:out value="${d.tipoHoras.descricao}" />)<br>
                        Status: ${d.status} |
                        Solicitadas: ${d.horasSolicitadas}h |
                        Concedidas:
                        <c:choose>
                            <c:when test="${d.horasConcedidas != null}">${d.horasConcedidas}h</c:when>
                            <c:otherwise>-</c:otherwise>
                        </c:choose><br>
                        <c:if test="${not empty d.observacaoParecerPublico}">
                            Parecer anterior: <c:out value="${d.observacaoParecerPublico}" /><br>
                        </c:if>
                        <c:if test="${not empty d.observacaoAdministrativa}">
                            <small>Obs. administrativa: <c:out value="${d.observacaoAdministrativa}" /></small><br>
                        </c:if>
                        <details>
                            <summary>Histórico desta solicitação</summary>
                            <ul>
                                <c:forEach items="${d.historicos}" var="h">
                                    <li>
                                        ${h.dataRegistro.format(formatoData)} &mdash; ${h.status}
                                        (<c:out value="${h.alteradoPor}" />):
                                        <c:out value="${h.observacaoOuParecer}" />
                                    </li>
                                </c:forEach>
                            </ul>
                        </details>
                    </li>
                </c:forEach>
            </ul>
        </div>
    </c:if>

    <c:if test="${podeEmitirParecer}">
        <section class="card">
            <h3>
                <c:choose>
                    <c:when test="${emRecurso}">Análise do recurso</c:when>
                    <c:otherwise>Parecer da comissão</c:otherwise>
                </c:choose>
            </h3>
            <form action="${ctx}/comissao/analise" method="post">
                <input type="hidden" name="id" value="${solicitacao.id}">
                <input type="hidden" name="acao" value="parecer">
                <div class="campo">
                    <label for="horasParecer">Horas concedidas (0 a ${solicitacao.horasSolicitadas}; 0 indefere)</label>
                    <input type="number" id="horasParecer" name="horasConcedidas" min="0" max="${solicitacao.horasSolicitadas}" required>
                </div>
                <div class="campo">
                    <label for="parecerPublico">Parecer público (visível ao aluno)</label>
                    <textarea id="parecerPublico" name="parecerPublico" rows="3" maxlength="1000" required></textarea>
                </div>
                <div class="campo">
                    <label for="obsAdmin">Observação administrativa (privada)</label>
                    <textarea id="obsAdmin" name="observacaoAdministrativa" rows="2" maxlength="1000"></textarea>
                </div>
                <button type="submit">Registrar parecer</button>
            </form>
        </section>
    </c:if>

    <c:if test="${podeEmitirParecerColegiado}">
        <section class="card">
            <h3>Parecer final do Colegiado</h3>
            <p>Esta decisão é definitiva: ao registrar, a solicitação passa automaticamente para CONCLUIDO.</p>
            <form action="${ctx}/comissao/analise" method="post"
                  onsubmit="return confirm('Registrar o parecer final do Colegiado? A solicitação será concluída.');">
                <input type="hidden" name="id" value="${solicitacao.id}">
                <input type="hidden" name="acao" value="parecerColegiado">
                <div class="campo">
                    <label for="horasColegiado">Horas concedidas (0 a ${solicitacao.horasSolicitadas}; 0 indefere)</label>
                    <input type="number" id="horasColegiado" name="horasConcedidas" min="0" max="${solicitacao.horasSolicitadas}" required>
                </div>
                <div class="campo">
                    <label for="parecerColegiado">Parecer público (visível ao aluno)</label>
                    <textarea id="parecerColegiado" name="parecerPublico" rows="3" maxlength="1000" required></textarea>
                </div>
                <div class="campo">
                    <label for="obsAdminColegiado">Observação administrativa (privada)</label>
                    <textarea id="obsAdminColegiado" name="observacaoAdministrativa" rows="2" maxlength="1000"></textarea>
                </div>
                <button type="submit">Registrar parecer do Colegiado</button>
            </form>
        </section>
    </c:if>

    <c:if test="${podeCorrigirNome}">
        <section class="card">
            <h3>Corrigir nome do documento</h3>
            <p>Use quando o nome informado pelo aluno divergir do comprovante. A correção fica registrada no histórico.</p>
            <form action="${ctx}/comissao/analise" method="post">
                <input type="hidden" name="id" value="${solicitacao.id}">
                <input type="hidden" name="acao" value="corrigirNome">
                <div class="campo">
                    <label for="novoNome">Nome do documento</label>
                    <input type="text" id="novoNome" name="novoNome" value="<c:out value='${solicitacao.nomeDocumento}' />" required>
                </div>
                <button type="submit">Salvar nome</button>
            </form>
        </section>
    </c:if>

    <c:if test="${podeCancelar}">
        <section class="card perigo">
            <h3>Cancelamento administrativo</h3>
            <p>A solicitação deixa de aparecer nas filas e as horas dela deixam de contar. Só o Coordenador pode restaurá-la.</p>
            <form action="${ctx}/comissao/analise" method="post"
                  onsubmit="return confirm('Cancelar administrativamente esta solicitação?');">
                <input type="hidden" name="id" value="${solicitacao.id}">
                <input type="hidden" name="acao" value="cancelar">
                <div class="campo">
                    <label for="motivoCancelamento">Motivo (obrigatório)</label>
                    <input type="text" id="motivoCancelamento" name="motivo" required>
                </div>
                <button type="submit">Cancelar solicitação</button>
            </form>
        </section>
    </c:if>

    <c:if test="${podeRestaurar}">
        <section class="card">
            <h3>Restaurar solicitação</h3>
            <p>Devolve a solicitação ao status que ela tinha antes do cancelamento.</p>
            <form action="${ctx}/comissao/analise" method="post">
                <input type="hidden" name="id" value="${solicitacao.id}">
                <input type="hidden" name="acao" value="restaurar">
                <div class="campo">
                    <label for="motivoRestauracao">Motivo (opcional)</label>
                    <input type="text" id="motivoRestauracao" name="motivo">
                </div>
                <button type="submit">Restaurar</button>
            </form>
        </section>
    </c:if>

    <h3>Histórico (trilha de auditoria)</h3>
    <div class="table-wrap">
    <table>
        <thead>
            <tr>
                <th>Data</th>
                <th>Status</th>
                <th>Responsável</th>
                <th>Observação / parecer</th>
                <th>Obs. administrativa</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach items="${solicitacao.historicos}" var="h">
                <tr>
                    <td>${h.dataRegistro.format(formatoData)}</td>
                    <td><span class="status status--${h.status.name().toLowerCase()}">${h.status}</span></td>
                    <td>
                        <c:out value="${h.alteradoPor}" />
                        <c:if test="${not empty h.atuacaoResponsavel}">
                            <br>Perfil na época: <c:out value="${h.atuacaoResponsavel.perfil}" />
                        </c:if>
                    </td>
                    <td><c:out value="${h.observacaoOuParecer}" /></td>
                    <td><c:out value="${h.observacaoAdministrativa}" /></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    </div>
    </main>
    <footer class="app-footer">
        <p><strong>SGHA</strong>Gestão de horas acadêmicas</p>
        <p>© 2026 SGHA</p>
    </footer>
</body>
</html>
