<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>SGHA - Gestão de membros</title>
    <style>
        body { font-family: sans-serif; max-width: 1100px; margin: 24px auto; padding: 0 16px; }
        header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #ccc; padding-bottom: 12px; }
        section { border: 1px solid #ddd; border-radius: 4px; padding: 16px; margin: 20px 0; }
        form.novo-membro { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 10px; }
        label { display: block; font-weight: bold; margin-bottom: 4px; }
        input, select { width: 100%; box-sizing: border-box; padding: 7px; }
        table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; vertical-align: top; }
        th { background: #f4f4f4; }
        .erro { background: #fee; border: 1px solid #c33; color: #900; padding: 10px; margin: 12px 0; }
        .sucesso { background: #efe; border: 1px solid #393; padding: 10px; margin: 12px 0; }
        .acoes form { margin: 8px 0; }
        .acoes input[type="date"] { max-width: 180px; }
        button { margin-top: 6px; }
    </style>
</head>
<body>
    <header>
        <div>
            <strong>Gestão da comissão</strong>
            — <c:out value="${requestScope.atuacao.membro.nomeCompleto}" />
        </div>
        <nav>
            <a href="${pageContext.request.contextPath}/comissao/painel">Voltar ao painel</a> |
            <a href="${pageContext.request.contextPath}/comissao/logout">Sair</a>
        </nav>
    </header>

    <c:if test="${not empty erro}">
        <div class="erro"><c:out value="${erro}" /></div>
    </c:if>
    <c:if test="${param.salvo == '1'}">
        <div class="sucesso">Alteração salva.</div>
    </c:if>

    <section>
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

    <section>
        <h2>Membros e atuações</h2>
        <c:choose>
            <c:when test="${empty requestScope.membros}"><p>Nenhum membro cadastrado.</p></c:when>
            <c:otherwise>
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
            </c:otherwise>
        </c:choose>
    </section>
</body>
</html>
