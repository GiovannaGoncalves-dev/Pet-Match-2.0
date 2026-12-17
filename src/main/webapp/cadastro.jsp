<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String erro = (String) request.getAttribute("erro");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Cadastro — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/index.jsp">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/index.jsp">Vitrine</a>
      <a href="<%= request.getContextPath() %>/login">Entrar</a>
    </nav>
  </header>

  <main class="auth-wrapper">
    <section class="card">
      <h1>Criar Conta</h1>
      <p class="subtitle">Selecione se você deseja adotar um animal ou cadastrar pets resgatados.</p>

      <% if (erro != null) { %>
        <div class="alert alert-error"><%= erro %></div>
      <% } %>

      <form action="<%= request.getContextPath() %>/auth" method="post">
        <input type="hidden" name="acao" value="cadastrar" />

        <div class="profile-toggle">
          <label class="profile-option">
            <input type="radio" name="papel" value="ADOTANTE" checked onchange="alternarPerfil()" />
            Sou Adotante
          </label>
          <label class="profile-option">
            <input type="radio" name="papel" value="ANUNCIANTE" onchange="alternarPerfil()" />
            Protetor / ONG
          </label>
        </div>

        <div class="form-group">
          <label for="nome">Nome completo ou nome da ONG *</label>
          <input type="text" id="nome" name="nome" maxlength="100" required />
        </div>

        <div class="form-group">
          <label for="email">E-mail *</label>
          <input type="email" id="email" name="email" maxlength="100" required />
        </div>

        <div class="form-group">
          <label for="senha">Senha *</label>
          <input type="password" id="senha" name="senha" minlength="6" maxlength="100" required />
        </div>

        <div class="form-group">
          <label for="telefone">Telefone / WhatsApp *</label>
          <input type="text" id="telefone" name="telefone" maxlength="20"
                 placeholder="Ex.: 5511999990000" required />
        </div>

        <div class="form-group">
          <label for="cidade">Cidade *</label>
          <input type="text" id="cidade" name="cidade" maxlength="80"
                 placeholder="Ex.: São Paulo" required />
        </div>

        <!-- Campos exclusivos de Adotante -->
        <div id="campos-adotante">
          <div class="form-group">
            <label for="tipoPreferido">Espécie de interesse (opcional)</label>
            <select id="tipoPreferido" name="tipoPreferido">
              <option value="">Qualquer espécie</option>
              <option value="Cachorro">Cachorro</option>
              <option value="Gato">Gato</option>
            </select>
          </div>
        </div>

        <!-- Campos exclusivos de Protetor / ONG / Empresa -->
        <div id="campos-anunciante" class="hidden">
          <div class="form-group">
            <label for="tipoPerfil">Tipo de perfil</label>
            <select id="tipoPerfil" name="tipoPerfil">
              <option value="Protetor">Protetor Independente</option>
              <option value="ONG">ONG</option>
              <option value="Empresa">Empresa Parceira</option>
            </select>
          </div>

          <div class="form-group">
            <label for="chavePix">Chave Pix para doações (opcional)</label>
            <input type="text" id="chavePix" name="chavePix" maxlength="100" />
          </div>

          <div class="form-group">
            <label for="redeSocial">Rede social (opcional)</label>
            <input type="text" id="redeSocial" name="redeSocial" maxlength="100"
                   placeholder="Ex.: @patinhasfelizes" />
          </div>
        </div>

        <button type="submit" class="btn">Finalizar Cadastro</button>
      </form>

      <p class="auth-footer">
        Já tem conta?
        <a href="<%= request.getContextPath() %>/login">Fazer login</a>
      </p>
    </section>
  </main>

  <script>
    function alternarPerfil() {
      const papel = document.querySelector('input[name="papel"]:checked').value;
      const ehAnunciante = papel === "ANUNCIANTE";
      document.getElementById("campos-adotante").classList.toggle("hidden", ehAnunciante);
      document.getElementById("campos-anunciante").classList.toggle("hidden", !ehAnunciante);
    }
  </script>
</body>
</html>
