<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Gestão de membros</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sgha.css">
</head>
<body class="page page--app page--member-management">
    <header class="app-header">
        <div class="app-header__inner">
            <a class="app-header__brand" href="${pageContext.request.contextPath}/comissao/painel">SGHA</a>
            <div class="app-header__identity">
                <strong>Coordenação</strong>
                <span>— <c:out value="${requestScope.atuacao.membro.nomeCompleto}" /></span>
            </div>
            <nav class="app-header__links" aria-label="Navegação da conta">
                <a href="${pageContext.request.contextPath}/comissao/painel">Voltar ao painel</a>
                <a class="button" href="${pageContext.request.contextPath}/comissao/logout">Sair</a>
            </nav>
        </div>
    </header>

    <main class="page-container">
    <div class="page-intro">
        <h1>Gestão de membros</h1>
        <p>Cadastre contas e organize perfis e períodos de atuação.</p>
    </div>

    <c:if test="${not empty erro}">
        <div class="erro" role="alert"><c:out value="${erro}" /></div>
    </c:if>
    <c:if test="${param.salvo == '1'}">
        <div class="sucesso" role="status">Alteração salva.</div>
    </c:if>

    <section class="card">
        <h2>Cadastrar membro</h2>
        <p>O cadastro já inclui a primeira atuação. Os dados de acesso não aparecem na listagem.</p>
        <form class="novo-membro" action="${pageContext.request.contextPath}/coordenacao/membros" method="post">
            <input type="hidden" name="acao" value="cadastrar">
            <div><label for="nomeCompleto">Nome completo</label><input id="nomeCompleto" name="nomeCompleto" required maxlength="160"></div>
            <div><label for="username">Usuário</label><input id="username" name="username" required maxlength="80" autocomplete="off"></div>
            <div><label for="senha">Senha inicial</label><input id="senha" name="senha" type="password" required maxlength="120" autocomplete="new-password"></div>
            <div><label for="email">E-mail</label><input id="email" name="email" type="email" required maxlength="160"></div>
            <div><label for="departamento">Departamento</label><input id="departamento" name="departamento" required maxlength="160"></div>
            <div><label for="formacao">Formação</label><input id="formacao" name="formacao" required maxlength="120"></div>
            <div>
                <label for="perfilNovo">Perfil inicial</label>
                <select id="perfilNovo" name="perfil" required>
                    <option value="">Selecione...</option>
                    <c:forEach items="${requestScope.perfis}" var="perfil"><option value="${perfil.name()}"><c:out value="${perfil}" /></option></c:forEach>
                </select>
            </div>
            <div><label for="inicioNovo">Início da atuação</label><input id="inicioNovo" name="dataInicio" type="date" value="${requestScope.hoje}" required></div>
            <div><label for="validadeNova">Fim previsto (opcional)</label><input id="validadeNova" name="dataValidade" type="date"></div>
            <div><button type="submit">Cadastrar membro</button></div>
        </form>
    </section>

    <section class="card">
        <h2>Membros e atuações</h2>
        <c:choose>
            <c:when test="${empty requestScope.membros}"><p>Nenhum membro cadastrado.</p></c:when>
            <c:otherwise>
                <div class="table-wrap">
                <table>
                    <thead><tr><th>Membro</th><th>Conta</th><th>Atuações</th><th>Nova atuação</th></tr></thead>
                    <tbody>
                        <c:forEach items="${requestScope.membros}" var="m">
                            <tr>
                                <td>
                                    <strong><c:out value="${m.nomeCompleto}" /></strong><br>
                                    <c:out value="${m.email}" /><br>
                                    <small><c:out value="${m.departamento}" /> — <c:out value="${m.formacao}" /></small>
                                </td>
                                <td>
                                    <c:out value="${m.username}" /><br>
                                    <c:choose>
                                        <c:when test="${m.ativo}">Ativa — login somente durante mandato vigente</c:when>
                                        <c:otherwise>Inativa — sem atuação vigente ou futura</c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:forEach items="${m.atuacoes}" var="a">
                                        <div>
                                            <strong><c:out value="${a.perfil}" /></strong><br>
                                            De <c:out value="${a.dataInicio}" />
                                            <c:if test="${not empty a.dataValidade}"> até <c:out value="${a.dataValidade}" /></c:if>
                                            <c:if test="${empty a.dataValidade}"> sem data final</c:if><br>
                                            <c:choose><c:when test="${a.ativa}">Ativa</c:when><c:otherwise>Inativada</c:otherwise></c:choose>
                                            <c:if test="${a.ativa}">
                                                <div class="acoes">
                                                    <form action="${pageContext.request.contextPath}/coordenacao/membros" method="post">
                                                        <input type="hidden" name="acao" value="encerrar-atuacao">
                                                        <input type="hidden" name="atuacaoId" value="${a.id}">
                                                        <label>Encerrar em <input type="date" name="dataFim" value="${requestScope.hoje}" min="${a.dataInicio}" required></label>
                                                        <button type="submit">Encerrar mandato</button>
                                                    </form>
                                                    <form action="${pageContext.request.contextPath}/coordenacao/membros" method="post" onsubmit="return confirm('Inativar esta atuação agora?');">
                                                        <input type="hidden" name="acao" value="inativar-atuacao">
                                                        <input type="hidden" name="atuacaoId" value="${a.id}">
                                                        <button type="submit">Inativar agora</button>
                                                    </form>
                                                </div>
                                            </c:if>
                                        </div>
                                        <hr>
                                    </c:forEach>
                                </td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/coordenacao/membros" method="post">
                                        <input type="hidden" name="acao" value="adicionar-atuacao">
                                        <input type="hidden" name="membroId" value="${m.id}">
                                        <label>Perfil
                                            <select name="perfil" required>
                                                <option value="">Selecione...</option>
                                                <c:forEach items="${requestScope.perfis}" var="perfil"><option value="${perfil.name()}"><c:out value="${perfil}" /></option></c:forEach>
                                            </select>
                                        </label>
                                        <label>Início <input type="date" name="dataInicio" value="${requestScope.hoje}" required></label>
                                        <label>Fim previsto <input type="date" name="dataValidade"></label>
                                        <button type="submit">Adicionar atuação</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
                </div>
            </c:otherwise>
        </c:choose>
    </section>
    </main>
    <footer class="app-footer">
        <p><strong>SGHA</strong>Gestão de horas acadêmicas</p>
        <p>© 2026 SGHA</p>
    </footer>
</body>
</html>
