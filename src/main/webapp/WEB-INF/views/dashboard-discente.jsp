<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Painel do Discente</title>
    <style>
        body { font-family: sans-serif; max-width: 900px; margin: 24px auto; padding: 0 16px; }
        header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ccc; padding-bottom: 12px; }
        .card { border: 1px solid #ddd; padding: 16px; margin: 20px 0; border-radius: 4px; }
        .campo { margin-bottom: 12px; }
        label { display: block; font-weight: bold; margin-bottom: 4px; }
        input, select, textarea { width: 100%; padding: 8px; box-sizing: border-box; }
        table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; }
        th { background: #f4f4f4; }
        .painel { display: flex; gap: 12px; flex-wrap: wrap; }
        .painel div { flex: 1; min-width: 150px; border: 1px solid #ddd; padding: 12px; text-align: center; border-radius: 4px; }
        .painel strong { display: block; font-size: 1.6em; }
        details { margin-top: 6px; }
        .erro { background: #fee; border: 1px solid #c33; padding: 10px; margin: 12px 0; color: #900; }
    </style>
</head>
<body>
    <header>
        <div>
            <strong>Discente:</strong> <c:out value="${requestScope.discente.nomeCompleto}" /> |
            <strong>Matrícula:</strong> <c:out value="${requestScope.discente.matricula}" />
        </div>
        <a href="${pageContext.request.contextPath}/discente/logout">Sair (Logout)</a>
    </header>

    <c:if test="${not empty erro}">
        <div class="erro"><c:out value="${erro}" /></div>
    </c:if>

    <section class="card">
        <h2>Horas Homologadas</h2>
        <div class="painel">
            <div>Total geral<strong>${requestScope.totalHoras}h</strong></div>
            <c:forEach items="${requestScope.horasPorTipo}" var="par">
                <div><c:out value="${par.key.descricao}"/><strong>${par.value}h</strong></div>
            </c:forEach>
        </div>
    </section>

    <section class="card">
        <c:choose>
        <c:when test="${not empty requestScope.emEdicao}">
        <h2>Editar Rascunho #${requestScope.emEdicao.id}</h2>
        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post" enctype="multipart/form-data">
            <input type="hidden" name="acao" value="editar">
            <input type="hidden" name="idSolicitacao" value="${requestScope.emEdicao.id}">
            <div class="campo">
                <label for="nomeDocumento">Título / Nome do Documento</label>
                <input type="text" id="nomeDocumento" name="nomeDocumento" value="<c:out value='${requestScope.emEdicao.nomeDocumento}'/>" required>
            </div>
            <div class="campo">
                <label for="tipoHoras">Comissão Destino</label>
                <select id="tipoHoras" name="tipoHoras" required>
                    <c:forEach items="${requestScope.tiposHoras}" var="tipo">
                        <option value="${tipo.name()}" ${tipo == requestScope.emEdicao.tipoHoras ? 'selected' : ''}>${tipo}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="campo">
                <label for="horasSolicitadas">Quantidade de Horas Pretendidas</label>
                <input type="text" id="horasSolicitadas" name="horasSolicitadas" inputmode="numeric" pattern="[0-9]+" maxlength="4" title="Digite apenas números inteiros" value="${requestScope.emEdicao.horasSolicitadas}" required>
            </div>
            <div class="campo">
                <label for="arquivoComprovante">Substituir comprovante (opcional)</label>
                <input type="file" id="arquivoComprovante" name="arquivoComprovante" accept=".pdf,.png,.jpg,.jpeg">
            </div>
            <div class="campo">
                <label for="observacaoDiscente">Observação do Discente</label>
                <textarea id="observacaoDiscente" name="observacaoDiscente" rows="3"><c:out value="${requestScope.emEdicao.observacaoDiscente}"/></textarea>
            </div>
            <button type="submit">Salvar Alterações</button>
            <a href="${pageContext.request.contextPath}/discente/solicitacoes">Cancelar edição</a>
        </form>
        </c:when>
        <c:otherwise>
        <h2>Nova Solicitação de Carga Horária</h2>
        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post" enctype="multipart/form-data">
            <div class="campo">
                <label for="nomeDocumento">Título / Nome do Documento</label>
                <input type="text" id="nomeDocumento" name="nomeDocumento" required>
            </div>
            <div class="campo">
                <label for="tipoHoras">Comissão Destino</label>
                <select id="tipoHoras" name="tipoHoras" required>
                    <option value="">Selecione...</option>
                    <c:forEach items="${requestScope.tiposHoras}" var="tipo">
                        <option value="${tipo.name()}">${tipo}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="campo">
                <label for="horasSolicitadas">Quantidade de Horas Pretendidas</label>
                <input type="text" id="horasSolicitadas" name="horasSolicitadas" inputmode="numeric" pattern="[0-9]+" maxlength="4" title="Digite apenas números inteiros" required>
            </div>
            <div class="campo">
                <label for="arquivoComprovante">Comprovante (PDF, PNG ou JPEG - máx. 5 MB)</label>
                <input type="file" id="arquivoComprovante" name="arquivoComprovante" accept=".pdf,.png,.jpg,.jpeg" required>
            </div>
            <div class="campo">
                <label for="observacaoDiscente">Observação do Discente (opcional)</label>
                <textarea id="observacaoDiscente" name="observacaoDiscente" rows="3"></textarea>
            </div>
            <button type="submit">Salvar Solicitação</button>
        </form>
        </c:otherwise>
        </c:choose>
    </section>

    <section>
        <h2>Minhas Solicitações</h2>
        <c:choose>
            <c:when test="${empty requestScope.solicitacoes}">
                <p>Nenhuma solicitação cadastrada até o momento.</p>
            </c:when>
            <c:otherwise>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Documento</th>
                            <th>Categoria</th>
                            <th>Horas Solicitadas</th>
                            <th>Concedidas / Parecer</th>
                            <th>Status</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${requestScope.solicitacoes}" var="s">
                            <tr>
                                <td>${s.id}</td>
                                <td>
                                    <c:out value="${s.nomeDocumento}" /><br>
                                    <a href="${pageContext.request.contextPath}/comprovante?id=${s.id}" target="_blank" rel="noopener">Ver comprovante</a>
                                    <details>
                                        <summary>Histórico</summary>
                                        <ol>
                                            <c:forEach items="${s.historicos}" var="h">
                                                <li>
                                                    <strong><c:out value="${h.status}" /></strong>
                                                    — <c:out value="${h.dataRegistro}" /><br>
                                                    <c:if test="${not empty h.atuacaoResponsavel}">
                                                        Responsável: <c:out value="${h.atuacaoResponsavel.membro.nomeCompleto}" />
                                                        (perfil: <c:out value="${h.atuacaoResponsavel.perfil}" />)
                                                    </c:if>
                                                    <c:if test="${empty h.atuacaoResponsavel}">
                                                        Responsável: <c:out value="${h.alteradoPor}" />
                                                    </c:if>
                                                    <c:if test="${not empty h.observacaoOuParecer}">
                                                        <br><c:out value="${h.observacaoOuParecer}" />
                                                    </c:if>
                                                </li>
                                            </c:forEach>
                                        </ol>
                                    </details>
                                </td>
                                <td>${s.tipoHoras}</td>
                                <td>${s.horasSolicitadas}h</td>
                                <td><c:if test="${s.horasConcedidas != null}">${s.horasConcedidas}h<br></c:if><c:out value="${s.observacaoParecerPublico}"/></td>
                                <td>${s.status}</td>
                                <td>
                                    <c:if test="${s.status.name() == 'CRIADA'}">
                                        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post" style="display:inline;">
                                            <input type="hidden" name="acao" value="enviar">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <button type="submit">Enviar para Comissão</button>
                                        </form>
                                        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post" style="display:inline;"
                                        onsubmit="return confirm('Deseja realmente excluir esta solicitação?');">
                                        <input type="hidden" name="acao" value="excluir">
                                        <input type="hidden" name="idSolicitacao" value="${s.id}">
                                        <button type="submit">Excluir</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${s.permiteAlterar}">
                                        <a href="${pageContext.request.contextPath}/discente/solicitacoes?editar=${s.id}">Editar</a>
                                    </c:if>
                                    <c:if test="${s.permiteAceitar}">
                                        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post" style="display:inline;"
                                              onsubmit="return confirm('Aceitar o parecer? A solicitação será concluída.');">
                                            <input type="hidden" name="acao" value="aceitar">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <button type="submit">Aceitar parecer</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${s.permiteRecurso}">
                                    <details>
                                        <summary>Abrir recurso</summary>
                                        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post">
                                            <input type="hidden" name="acao" value="recurso">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <textarea name="justificativa" rows="2" placeholder="Justificativa do recurso" required></textarea>
                                            <button type="submit">Confirmar</button>
                                        </form>
                                    </details>
                                    </c:if>
                                    <c:if test="${s.permiteRecursoColegiado}">
                                    <details>
                                        <summary>Recurso ao Colegiado</summary>
                                        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post">
                                            <input type="hidden" name="acao" value="recursoColegiado">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <textarea name="justificativa" rows="2" placeholder="Justificativa do recurso ao Colegiado" required></textarea>
                                            <button type="submit">Confirmar</button>
                                        </form>
                                    </details>
                                    </c:if>
                                    <c:if test="${s.permiteCancelar}">
                                    <details>
                                        <summary>Cancelar</summary>
                                        <form action="${pageContext.request.contextPath}/discente/solicitacoes" method="post">
                                            <input type="hidden" name="acao" value="cancelar">
                                            <input type="hidden" name="idSolicitacao" value="${s.id}">
                                            <textarea name="justificativa" rows="2" placeholder="Motivo do cancelamento" required></textarea>
                                            <button type="submit">Confirmar</button>
                                        </form>
                                    </details>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </c:otherwise>
        </c:choose>
    </section>
    <script>
        document.querySelectorAll('input[name="horasSolicitadas"]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = campo.value.replace(/\D/g, '');
            });
        });
    </script>
</body>
</html>
