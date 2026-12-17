<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.model.Pet, br.com.petmach.model.Usuario" %>
<%
    Pet pet = (Pet) request.getAttribute("pet");
    if (pet == null) {
        response.sendRedirect(request.getContextPath() + "/recomendacoes");
        return;
    }

    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    boolean ehDono = (usuarioLogado != null && usuarioLogado.isAnunciante()
        && usuarioLogado.getId() == pet.getIdAnunciante());
    String msg = request.getParameter("msg");

    String fotoSrc = null;
    if (pet.getFotoUrl() != null && !pet.getFotoUrl().isBlank()) {
        fotoSrc = pet.getFotoUrl().startsWith("http")
            ? pet.getFotoUrl()
            : request.getContextPath() + "/" + pet.getFotoUrl();
    }

    String telLimpo = pet.getWhatsappAnunciante() != null
        ? pet.getWhatsappAnunciante().replaceAll("\\D", "")
        : "";
    if (!telLimpo.isEmpty() && !telLimpo.startsWith("55")) {
        telLimpo = "55" + telLimpo;
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title><%= pet.getNome() %> — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <% if (usuarioLogado != null) { %>
        <% if (usuarioLogado.isAnunciante()) { %>
          <a href="<%= request.getContextPath() %>/painel-protetor">Meu Painel</a>
          <a href="<%= request.getContextPath() %>/cadastro-pet">Cadastrar pet</a>
        <% } else { %>
          <a href="<%= request.getContextPath() %>/painel-adotante.jsp">Solicitações</a>
        <% } %>
        <a class="nav-logout" href="<%= request.getContextPath() %>/logout">Sair</a>
      <% } else { %>
        <a href="<%= request.getContextPath() %>/login">Entrar</a>
      <% } %>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <% if ("salvo".equals(msg)) { %>
        <div class="alert alert-success">Animal salvo com sucesso!</div>
      <% } else if ("solicitado".equals(msg)) { %>
        <div class="alert alert-success">Solicitação de adoção enviada com sucesso! O responsável irá analisar seu perfil.</div>
      <% } else if ("ja_solicitado".equals(msg)) { %>
        <div class="alert alert-error">Você já possui uma solicitação em andamento para este animal.</div>
      <% } else if ("indisponivel".equals(msg)) { %>
        <div class="alert alert-error">Este animal já foi adotado ou não está mais disponível.</div>
      <% } %>

      <div class="pet-detail-grid">
        <div>
          <% if (fotoSrc != null) { %>
            <img class="pet-photo" src="<%= fotoSrc %>" alt="Foto de <%= pet.getNome() %>" />
          <% } else { %>
            <div class="pet-photo-placeholder">Sem foto cadastrada</div>
          <% } %>
        </div>

        <div>
          <h1><%= pet.getNome() %></h1>
          <p class="subtitle" style="margin-bottom: 0.75rem;">
            <%= pet.getEspecie() %> • <%= pet.getPorte() %> • <%= pet.getSexo() %>
            <%= (pet.getIdade() != null && !pet.getIdade().isBlank()) ? " • " + pet.getIdade() : "" %>
            • <%= pet.getCidade() %>
          </p>

          <div class="badge-group">
            <span class="badge">● <%= "Adotado".equalsIgnoreCase(pet.getStatus()) ? "Adotado" : "Disponível" %></span>
            <% if (pet.getTotalSolicitacoes() > 0) { %>
              <span class="badge badge-peach"><%= pet.getTotalSolicitacoes() %> <%= pet.getTotalSolicitacoes() == 1 ? "solicitação" : "solicitações" %></span>
            <% } %>
            <span class="badge <%= pet.isVacinado() ? "" : "badge-muted" %>"><%= pet.isVacinado() ? "Vacinado" : "Não vacinado" %></span>
            <span class="badge <%= pet.isCastrado() ? "" : "badge-muted" %>"><%= pet.isCastrado() ? "Castrado" : "Não castrado" %></span>
            <span class="badge <%= pet.isVermifugado() ? "" : "badge-muted" %>"><%= pet.isVermifugado() ? "Vermifugado" : "Não vermifugado" %></span>
            <% if (pet.getTemperamento() != null && !pet.getTemperamento().isBlank()) { %>
              <span class="badge badge-peach">Temperamento: <%= pet.getTemperamento() %></span>
            <% } %>
          </div>

          <% if (pet.getNecessidadesEspeciais() != null && !pet.getNecessidadesEspeciais().isBlank() && !"Nenhuma".equalsIgnoreCase(pet.getNecessidadesEspeciais())) { %>
            <p><strong>Necessidades especiais:</strong> <%= pet.getNecessidadesEspeciais() %></p>
          <% } %>

          <% if (pet.getHistoriaResgate() != null && !pet.getHistoriaResgate().isBlank()) { %>
            <p style="margin-top: 0.5rem;"><strong>História:</strong> <%= pet.getHistoriaResgate() %></p>
          <% } %>

          <p style="margin-top: 0.75rem; color: var(--muted);">
            <strong>Responsável:</strong> <%= pet.getNomeAnunciante() %>
          </p>

          <div style="display: flex; gap: 0.75rem; flex-wrap: wrap; margin-top: 1.1rem;">
            <% if (ehDono) { %>
              <a class="btn" href="<%= request.getContextPath() %>/cadastro-pet?id=<%= pet.getIdPet() %>">Editar animal</a>
            <% } else if (!telLimpo.isEmpty()) { %>
              <a class="btn btn-whatsapp btn-auto" href="https://wa.me/<%= telLimpo %>" target="_blank" rel="noopener noreferrer">Falar no WhatsApp</a>
            <% } %>
          </div>
        </div>
      </div>

      <% if (usuarioLogado != null && usuarioLogado.isAdotante() && !"Adotado".equalsIgnoreCase(pet.getStatus())) { %>
        <h2 class="section-title">Quero Adotar <%= pet.getNome() %></h2>
        <form action="<%= request.getContextPath() %>/adocao" method="post">
          <input type="hidden" name="acao" value="solicitar" />
          <input type="hidden" name="idPet" value="<%= pet.getIdPet() %>" />

          <div class="form-grid">
            <div class="form-group">
              <label for="tipoMoradia">Tipo de moradia *</label>
              <select id="tipoMoradia" name="tipoMoradia" required>
                <option value="Apartamento">Apartamento</option>
                <option value="Casa sem quintal">Casa sem quintal</option>
                <option value="Casa com quintal">Casa com quintal</option>
              </select>
            </div>
          </div>

          <div class="checkbox-row">
            <label><input type="checkbox" name="possuiOutrosAnimais" /> Já possuo outros animais em casa</label>
          </div>

          <div class="form-group">
            <label for="mensagemInteresse">Mensagem para o responsável *</label>
            <textarea id="mensagemInteresse" name="mensagemInteresse" rows="3" required placeholder="Conte sobre sua rotina, espaço e por que deseja adotar..."></textarea>
          </div>

          <button class="btn" type="submit">Enviar solicitação de adoção</button>
        </form>
      <% } %>
    </section>

    <!-- Critérios Quantitativos em seção separada com barras segmentadas -->
    <section style="margin-top: 1.75rem;">
      <div style="display: flex; align-items: center; gap: 0.65rem; flex-wrap: wrap;">
        <h2 style="font-size: 1.15rem; color: var(--primary); margin: 0;">Critérios Quantitativos (Matriz TOPSIS)</h2>
        <span class="badge">Modelo de Apoio à Decisão</span>
      </div>

      <div class="criteria-list">
        <%
          String[] nomesCriterios = {"Porte (1–5)", "Energia (1–5)", "Sociabilidade (1–5)", "Independência (1–5)", "Custo Mensal (1–5)", "Índice de Saúde (1–5)"};
          int[] valoresCriterios = {pet.getEscalaPorte(), pet.getNivelEnergia(), pet.getSociabilidade(), pet.getIndependencia(), pet.getCustoManutencao(), pet.getIndiceSaude()};
          for (int c = 0; c < nomesCriterios.length; c++) {
        %>
          <div class="criteria-item <%= (c % 2 == 1) ? "tone-mint" : "" %>">
            <span><%= nomesCriterios[c] %></span>
            <strong><%= valoresCriterios[c] %> / 5</strong>
            <div class="seg-bar">
              <% for (int s = 1; s <= 5; s++) { %>
                <i class="<%= s <= valoresCriterios[c] ? "filled" : "" %>"></i>
              <% } %>
            </div>
          </div>
        <% } %>
      </div>
    </section>
  </main>
</body>
</html>
