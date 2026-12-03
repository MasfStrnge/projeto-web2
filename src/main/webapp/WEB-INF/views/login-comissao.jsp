<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %> <%@
taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8" />
    <title>SGHA - Acesso da Comissão</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sgha.css" />
  </head>
  <body class="page page--auth page--commission-login">
    <header class="site-header">
      <div class="site-header__inner">
        <a class="site-header__brand" href="${pageContext.request.contextPath}/index.jsp">SGHA</a>
        <span class="site-header__caption">Área institucional</span>
      </div>
    </header>

    <main class="auth-main">
      <section class="auth-card auth-card--wide" aria-labelledby="access-title">
        <div class="auth-card__intro">
          <h1 id="access-title">Acesso da comissão</h1>
          <p>Comissão, Coordenação e Secretaria</p>
        </div>

        <p><a href="${pageContext.request.contextPath}/index.jsp">← Voltar ao portal do discente</a></p>

        <c:if test="${not empty erro}">
          <div class="erro" role="alert"><c:out value="${erro}" /></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/comissao/login" method="post">
          <div class="campo">
            <label for="username">Usuário</label>
            <input type="text" id="username" name="username" autocomplete="username" required />
          </div>
          <div class="campo">
            <label for="senha">Senha</label>
            <input type="password" id="senha" name="senha" autocomplete="current-password" required />
          </div>
          <button type="submit">Entrar</button>
        </form>

        <div class="demo">
          <strong>Contas de demonstração cadastradas no banco (senha: <code>123</code>):</strong>
          <ul>
            <li><code>extensao</code> — Comissão de Extensão</li>
            <li><code>complementar</code> — Comissão de Atividades Complementares</li>
            <li><code>estagio</code> — Comissão de Estágio</li>
            <li><code>coordenador</code> — Coordenador do Curso</li>
            <li><code>secretario</code> — Secretário do Curso (somente consulta)</li>
            <li><code>exmembro</code> — Conta inativa (testa bloqueio de login)</li>
          </ul>
        </div>
      </section>
    </main>

    <footer class="site-footer">
      <p><strong>SGHA</strong>Gestão de horas acadêmicas</p>
      <p>© 2026 SGHA</p>
    </footer>
  </body>
</html>
