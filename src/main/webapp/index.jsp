<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %> <%@
taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8" />
    <title>SGHA - Acesso do Discente</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sgha.css" />
  </head>
  <body class="page page--auth">
    <header class="site-header">
      <div class="site-header__inner">
        <a class="site-header__brand" href="${pageContext.request.contextPath}/index.jsp">SGHA</a>
        <span class="site-header__caption">Sistema de Gestão de Horas Acadêmicas</span>
      </div>
    </header>

    <main class="auth-main">
      <section class="auth-card" aria-labelledby="access-title">
        <div class="auth-card__intro">
          <h1 id="access-title">Acesso do discente</h1>
          <p>Informe seu nome completo e matrícula para acessar ou iniciar seu cadastro.</p>
        </div>

        <c:if test="${param.expirada == '1'}">
          <div class="aviso" role="status">
            Sua sessão expirou por inatividade (2 minutos). Identifique-se novamente.
          </div>
        </c:if>

        <c:if test="${not empty erro}">
          <div class="erro" role="alert"><c:out value="${erro}" /></div>
        </c:if>

        <form action="${pageContext.request.contextPath}/discente/acesso" method="post">
          <div class="campo">
            <label for="nomeCompleto">Nome completo</label>
            <input type="text" id="nomeCompleto" name="nomeCompleto" autocomplete="name" required />
          </div>
          <div class="campo">
            <label for="matricula">Matrícula</label>
            <input type="text" id="matricula" name="matricula" autocomplete="username" required />
          </div>
          <button type="submit">Entrar no portal do discente</button>
        </form>

        <p class="auth-card__switch">
          <a href="${pageContext.request.contextPath}/comissao/login">
            Acesso da Comissão, Coordenação ou Secretaria →
          </a>
        </p>
      </section>
    </main>

    <footer class="site-footer">
      <p><strong>SGHA</strong>Gestão de horas acadêmicas</p>
      <p>© 2026 SGHA</p>
    </footer>
  </body>
</html>
