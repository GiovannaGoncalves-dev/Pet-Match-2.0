<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String erro = (String) request.getAttribute("erro");
    String msg = request.getParameter("msg");
    String emailInformado = (String) request.getAttribute("emailInformado");
    String papelSelecionado = (String) request.getAttribute("papelSelecionado");
    if (emailInformado == null) emailInformado = "";
    if (papelSelecionado == null) papelSelecionado = "ADOTANTE";
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Entrar — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/index.jsp">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/index.jsp">Vitrine</a>
      <a href="<%= request.getContextPath() %>/cadastro">Criar conta</a>
    </nav>
  </header>

  <main class="auth-wrapper">
    <section class="card">
      <h1>Entrar no PetMatch</h1>
      <p class="subtitle">Escolha seu perfil para acessar a plataforma de adoção responsável.</p>

      <% if (erro != null) { %>
        <div class="alert alert-error"><%= erro %></div>
      <% } %>

      <% if ("cadastrado".equals(msg)) { %>
        <div class="alert alert-success">Cadastro realizado com sucesso! Faça login para continuar.</div>
      <% } else if ("logout".equals(msg)) { %>
        <div class="alert alert-success">Você saiu da sua conta com segurança.</div>
      <% } %>

      <form action="<%= request.getContextPath() %>/auth" method="post">
        <input type="hidden" name="acao" value="login" />

        <div class="profile-toggle">
          <label class="profile-option">
            <input type="radio" name="papel" value="ADOTANTE"
              <%= "ADOTANTE".equalsIgnoreCase(papelSelecionado) ? "checked" : "" %> />
            Quero Adotar
          </label>
          <label class="profile-option">
            <input type="radio" name="papel" value="ANUNCIANTE"
              <%= "ANUNCIANTE".equalsIgnoreCase(papelSelecionado) ? "checked" : "" %> />
            Protetor / ONG
          </label>
        </div>

        <div class="form-group">
          <label for="email">E-mail</label>
          <input type="email" id="email" name="email" value="<%= emailInformado %>"
                 placeholder="voce@email.com" required />
        </div>

        <div class="form-group">
          <label for="senha">Senha</label>
          <input type="password" id="senha" name="senha" placeholder="Sua senha" required />
        </div>

        <button type="submit" class="btn">Entrar</button>
      </form>

      <p class="auth-footer">
        Ainda não tem conta?
        <a href="<%= request.getContextPath() %>/cadastro">Cadastre-se aqui</a>
      </p>
    </section>
  </main>
</body>
</html>
