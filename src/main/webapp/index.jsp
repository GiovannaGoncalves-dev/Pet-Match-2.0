<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.dao.PerfilPreferenciaDAO, br.com.petmach.dao.PetDAO, br.com.petmach.model.PerfilPreferencia, br.com.petmach.model.Pet, br.com.petmach.model.PetRanqueado, br.com.petmach.model.Usuario, br.com.petmach.service.TopsisService, java.util.List" %>
<%
    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    @SuppressWarnings("unchecked")
    List<PetRanqueado> ranking = (List<PetRanqueado>) request.getAttribute("ranking");
    @SuppressWarnings("unchecked")
    List<Pet> pets = (List<Pet>) request.getAttribute("pets");
    Boolean perfilAusente = (Boolean) request.getAttribute("perfilAusente");

    if (ranking == null && pets == null) {
        try {
            List<Pet> disponiveis = new PetDAO().listarDisponiveis();
            if (usuarioLogado != null && usuarioLogado.isAdotante()) {
                PerfilPreferencia perfil = new PerfilPreferenciaDAO().buscarPorAdotante(usuarioLogado.getId());
                if (perfil != null) {
                    ranking = new TopsisService().ranquear(disponiveis, perfil);
                } else {
                    pets = disponiveis;
                    perfilAusente = Boolean.TRUE;
                }
            } else {
                pets = disponiveis;
            }
        } catch (Exception e) {
            request.setAttribute("erro", "Erro ao carregar vitrine: " + e.getMessage());
        }
    }

    String msg = request.getParameter("msg");
    String erro = (String) request.getAttribute("erro");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Vitrine de Adoção — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <% if (usuarioLogado != null) { %>
        <% if (usuarioLogado.isAdotante()) { %>
          <a href="<%= request.getContextPath() %>/questionario-perfil">Meu Perfil TOPSIS</a>
          <a href="<%= request.getContextPath() %>/painel-adotante.jsp">Minhas Adoções</a>
        <% } else { %>
          <a href="<%= request.getContextPath() %>/painel-protetor.jsp">Meu Painel</a>
          <a href="<%= request.getContextPath() %>/cadastro-pet">Cadastrar pet</a>
        <% } %>
        <a href="<%= request.getContextPath() %>/logout">Sair</a>
      <% } else { %>
        <a href="<%= request.getContextPath() %>/login">Entrar</a>
        <a href="<%= request.getContextPath() %>/cadastro">Criar conta</a>
      <% } %>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <div style="display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap;">
        <div>
          <h1><%= ranking != null ? "🐾 Pets Ranqueados para Você (TOPSIS)" : "🐾 Vitrine de Adoção Responsável" %></h1>
          <p class="subtitle" style="margin-bottom: 0;">
            <%= ranking != null
                ? "Ordenados pelo coeficiente de proximidade relativa (Ci) conforme suas preferências."
                : "Conheça os animais disponíveis para adoção responsável." %>
          </p>
        </div>
        <% if (usuarioLogado != null && usuarioLogado.isAdotante()) { %>
          <a class="btn" style="width: auto; text-decoration: none;" href="<%= request.getContextPath() %>/questionario-perfil">
            <%= ranking != null ? "Ajustar preferências" : "Responder questionário TOPSIS" %>
          </a>
        <% } %>
      </div>

      <% if ("perfil_salvo".equals(msg)) { %>
        <div class="alert alert-success" style="margin-top: 1rem;">Preferências salvas! Ranking TOPSIS atualizado.</div>
      <% } %>
      <% if (Boolean.TRUE.equals(perfilAusente)) { %>
        <div class="alert alert-success" style="margin-top: 1rem;">
          Responda ao <strong>Questionário TOPSIS</strong> para ver o percentual de compatibilidade de cada pet!
        </div>
      <% } %>
      <% if (erro != null) { %>
        <div class="alert alert-error" style="margin-top: 1rem;"><%= erro %></div>
      <% } %>

      <div class="pet-grid">
        <% if (ranking != null) {
             for (PetRanqueado item : ranking) {
               Pet p = item.getPet();
               String fotoSrc = (p.getFotoUrl() != null && !p.getFotoUrl().isBlank())
                   ? (p.getFotoUrl().startsWith("http") ? p.getFotoUrl() : request.getContextPath() + "/" + p.getFotoUrl())
                   : null;
        %>
          <article class="pet-card">
            <% if (fotoSrc != null) { %>
              <img class="pet-photo" style="border: none; border-radius: 0;" src="<%= fotoSrc %>" alt="<%= p.getNome() %>" />
            <% } else { %>
              <div class="pet-photo-placeholder" style="border: none; border-radius: 0;">Sem foto</div>
            <% } %>
            <div class="pet-card-body">
              <div class="pet-card-title">
                <strong>#<%= item.getPosicaoRanking() %> — <%= p.getNome() %></strong>
                <span class="match-badge"><%= String.format("%.1f%%", item.getPercentualMatch()) %> Match</span>
              </div>
              <span style="font-size: 0.88rem; color: var(--muted);"><%= p.getEspecie() %> • <%= p.getPorte() %> • <%= p.getCidade() %></span>
              <div class="badge-group" style="margin: 0.25rem 0 0.5rem;">
                <% if (p.isVacinado()) { %><span class="badge">Vacinado</span><% } %>
                <% if (p.isCastrado()) { %><span class="badge">Castrado</span><% } %>
              </div>
              <a class="btn" style="margin-top: auto; text-align: center; text-decoration: none;" href="<%= request.getContextPath() %>/detalhes-pet?id=<%= p.getIdPet() %>">Ver detalhes</a>
            </div>
          </article>
        <%   }
           } else if (pets != null) {
             for (Pet p : pets) {
               String fotoSrc = (p.getFotoUrl() != null && !p.getFotoUrl().isBlank())
                   ? (p.getFotoUrl().startsWith("http") ? p.getFotoUrl() : request.getContextPath() + "/" + p.getFotoUrl())
                   : null;
        %>
          <article class="pet-card">
            <% if (fotoSrc != null) { %>
              <img class="pet-photo" style="border: none; border-radius: 0;" src="<%= fotoSrc %>" alt="<%= p.getNome() %>" />
            <% } else { %>
              <div class="pet-photo-placeholder" style="border: none; border-radius: 0;">Sem foto</div>
            <% } %>
            <div class="pet-card-body">
              <div class="pet-card-title">
                <strong><%= p.getNome() %></strong>
                <span class="badge"><%= p.getStatus() %></span>
              </div>
              <span style="font-size: 0.88rem; color: var(--muted);"><%= p.getEspecie() %> • <%= p.getPorte() %> • <%= p.getCidade() %></span>
              <a class="btn" style="margin-top: auto; text-align: center; text-decoration: none;" href="<%= request.getContextPath() %>/detalhes-pet?id=<%= p.getIdPet() %>">Ver detalhes</a>
            </div>
          </article>
        <%   }
           } %>
      </div>
    </section>
  </main>
</body>
</html>
