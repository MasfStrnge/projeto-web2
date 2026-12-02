<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Análise da Solicitação ${solicitacao.id}</title>
    <style>
        body { font-family: sans-serif; max-width: 1000px; margin: 24px auto; padding: 0 16px; }
        header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ccc; padding-bottom: 12px; }
        table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; vertical-align: top; }
        th { background: #f4f4f4; }
        table.detalhes th { width: 30%; }
        .erro { background: #fee; border: 1px solid #c33; padding: 10px; margin: 12px 0; color: #900; }
        .sucesso { background: #efe; border: 1px solid #3a3; padding: 10px; margin: 12px 0; color: #060; }
        .aviso { background: #fff8e1; border: 2px solid #f0a500; padding: 12px; margin: 16px 0; }
        .aviso li { margin-bottom: 10px; }
        .card { border: 1px solid #ddd; padding: 16px; margin: 20px 0; border-radius: 4px; }
        .campo { margin-bottom: 12px; }
        label { display: block; font-weight: bold; margin-bottom: 4px; }
        input[type="text"], input[type="number"], textarea { width: 100%; padding: 8px; box-sizing: border-box; }
        .perigo { border-color: #c33; }
        details { margin-top: 6px; }
    </style>
</head>
<body>
    <header>
        <div>
            <strong>Servidor:</strong> <c:out value="${requestScope.atuacao.membro.nomeCompleto}" /> |
            <strong>Perfil Ativo:</strong> ${requestScope.atuacao.perfil}
        </div>
        <a href="${ctx}/comissao/logout">Sair</a>
    </header>

    <p><a href="${ctx}/comissao/painel">&larr; Voltar ao painel</a></p>

    <c:if test="${not empty erro}">
        <div class="erro"><c:out value="${erro}" /></div>
    </c:if>
    <c:if test="${not empty sucesso}">
        <div class="sucesso"><c:out value="${sucesso}" /></div>
    </c:if>

    <h2>Solicitação #${solicitacao.id}</h2>
    <table class="detalhes">
        <tr><th>Status</th><td><strong>${solicitacao.status}</strong></td></tr>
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

    <%-- Alerta de duplicidade: aparece antes dos formulários de parecer --%>
    <c:if test="${not empty duplicidades}">
        <div class="aviso">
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
                    <td>${h.status}</td>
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
</body>
</html>
