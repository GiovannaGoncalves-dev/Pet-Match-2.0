<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.dao.PetDAO, br.com.petmach.dao.SolicitacaoDAO, br.com.petmach.model.Pet, br.com.petmach.model.SolicitacaoAdocao, br.com.petmach.model.Usuario, java.util.List" %>
<%
    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    if (usuarioLogado == null || !usuarioLogado.isAnunciante()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Pet> meusPets = (List<Pet>) request.getAttribute("meusPets");
    @SuppressWarnings("unchecked")
    List<SolicitacaoAdocao> solicitacoes = (List<SolicitacaoAdocao>) request.getAttribute("solicitacoes");
    String erro = (String) request.getAttribute("erro");

    if (meusPets == null || solicitacoes == null) {
        try {
            if (meusPets == null) {
                meusPets = new PetDAO().listarPorAnunciante(usuarioLogado.getId());
            }
            if (solicitacoes == null) {
                solicitacoes = new SolicitacaoDAO().listarPorAnunciante(usuarioLogado.getId());
            }
        } catch (Exception e) {
            erro = "Erro ao carregar painel: " + e.getMessage();
            if (meusPets == null) meusPets = List.of();
            if (solicitacoes == null) solicitacoes = List.of();
        }
    }

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Painel do Protetor — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <a class="active" href="<%= request.getContextPath() %>/painel-protetor">Meu Painel</a>
      <a href="<%= request.getContextPath() %>/cadastro-pet">Cadastrar pet</a>
      <span class="user-pill"><%= usuarioLogado.getNome() %></span>
      <a class="nav-logout" href="<%= request.getContextPath() %>/logout">Sair</a>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <div style="display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap;">
        <div>
          <h1>Painel de <%= usuarioLogado.getNome() %> 🐾</h1>
          <p class="subtitle" style="margin-bottom: 0;">
            Gerencie suas solicitações de adoção e os animais cadastrados (<%= usuarioLogado.getTipoPerfil() != null ? usuarioLogado.getTipoPerfil() : "Anunciante" %>).
          </p>
        </div>
        <a class="btn btn-auto" href="<%= request.getContextPath() %>/cadastro-pet">+ Cadastrar novo animal</a>
      </div>

      <% if ("status_atualizado".equals(msg)) { %>
        <div class="alert alert-success" style="margin-top: 1rem;">Status da solicitação e do animal atualizado com sucesso!</div>
      <% } %>
      <% if (erro != null) { %>
        <div class="alert alert-error" style="margin-top: 1rem;"><%= erro %></div>
      <% } %>

      <h2 class="section-title">
        Solicitações de Adoção Recebidas
        <span class="section-count">(<%= solicitacoes.size() %>)</span>
      </h2>

      <% if (solicitacoes.isEmpty()) { %>
        <p style="color: var(--muted);">Nenhuma solicitação de adoção recebida até o momento.</p>
      <% } else { %>
        <div style="display: flex; flex-direction: column; gap: 1rem;">
          <% for (SolicitacaoAdocao s : solicitacoes) {
               String fotoSol = (s.getFotoPet() != null && !s.getFotoPet().isBlank())
                   ? (s.getFotoPet().startsWith("http") ? s.getFotoPet() : request.getContextPath() + "/" + s.getFotoPet())
                   : null;
               String statusSol = s.getStatusSolicitacao() != null ? s.getStatusSolicitacao() : "Enviada";
               String badgeClasse = "badge";
               if ("Recusada".equalsIgnoreCase(statusSol)) {
                   badgeClasse = "badge badge-danger";
               } else if ("Em Triagem".equalsIgnoreCase(statusSol) || "Em Análise".equalsIgnoreCase(statusSol)) {
                   badgeClasse = "badge badge-warning";
               }
          %>
            <div class="request-card">
              <div class="request-header">
                <strong><%= s.getNomePet() %> (<%= s.getEspeciePet() %>) — Status do pet: <%= s.getStatusPet() %></strong>
                <span class="<%= badgeClasse %>">Solicitação: <%= statusSol %></span>
              </div>

              <div class="request-body">
                <% if (fotoSol != null) { %>
                  <img class="thumb-photo" src="<%= fotoSol %>" alt="<%= s.getNomePet() %>" />
                <% } %>

                <div style="flex: 1; min-width: 240px;">
                  <div style="font-size: 0.9rem;">
                    Interessado: <strong><%= s.getNomeAdotante() %></strong> • <%= s.getCidadeAdotante() %> • Tel: <%= s.getTelefoneAdotante() %>
                  </div>
                  <div style="font-size: 0.86rem; color: var(--muted); margin-top: 0.15rem;">
                    Moradia: <%= s.getTipoMoradia() %> • Outros animais: <%= s.isPossuiOutrosAnimais() ? "Sim" : "Não" %> • Data: <%= s.getDataSolicitacao() %>
                  </div>
                  <% if (s.getMensagemInteresse() != null && !s.getMensagemInteresse().isBlank()) { %>
                    <div class="quote-box">"<%= s.getMensagemInteresse() %>"</div>
                  <% } %>
                </div>
              </div>

              <% if (!"Aprovada".equalsIgnoreCase(statusSol) && !"Recusada".equalsIgnoreCase(statusSol)) { %>
                <div style="display: flex; justify-content: flex-end; gap: 0.5rem; flex-wrap: wrap; margin-top: 0.9rem;">
                  <form action="<%= request.getContextPath() %>/adocao" method="post">
                    <input type="hidden" name="idSolicitacao" value="<%= s.getIdSolicitacao() %>" />
                    <input type="hidden" name="acao" value="triagem" />
                    <button class="btn btn-mint btn-auto" style="padding: 0.45rem 0.9rem; font-size: 0.86rem;" type="submit">Em Triagem</button>
                  </form>
                  <form action="<%= request.getContextPath() %>/adocao" method="post">
                    <input type="hidden" name="idSolicitacao" value="<%= s.getIdSolicitacao() %>" />
                    <input type="hidden" name="acao" value="aprovar" />
                    <button class="btn btn-auto" style="padding: 0.45rem 0.9rem; font-size: 0.86rem;" type="submit">Aprovar</button>
                  </form>
                  <form action="<%= request.getContextPath() %>/adocao" method="post">
                    <input type="hidden" name="idSolicitacao" value="<%= s.getIdSolicitacao() %>" />
                    <input type="hidden" name="acao" value="recusar" />
                    <button class="btn btn-secondary btn-auto" style="padding: 0.45rem 0.9rem; font-size: 0.86rem;" type="submit">Recusar</button>
                  </form>
                </div>
              <% } %>
            </div>
          <% } %>
        </div>
      <% } %>

      <h2 class="section-title">
        Meus Animais Cadastrados
        <span class="section-count">(<%= meusPets.size() %>)</span>
      </h2>

      <% if (meusPets.isEmpty()) { %>
        <p style="color: var(--muted);">Você ainda não cadastrou nenhum animal.</p>
      <% } else { %>
        <div style="display: flex; flex-direction: column; gap: 0.75rem;">
          <% for (Pet p : meusPets) {
               String fotoPet = (p.getFotoUrl() != null && !p.getFotoUrl().isBlank())
                   ? (p.getFotoUrl().startsWith("http") ? p.getFotoUrl() : request.getContextPath() + "/" + p.getFotoUrl())
                   : null;
          %>
            <div class="pet-row-card">
              <div style="display: flex; align-items: center; gap: 0.9rem;">
                <% if (fotoPet != null) { %>
                  <img class="thumb-photo" style="width: 56px; height: 56px;" src="<%= fotoPet %>" alt="<%= p.getNome() %>" />
                <% } %>
                <div>
                  <strong style="font-size: 1rem;"><%= p.getNome() %></strong>
                  <div style="font-size: 0.86rem; color: var(--muted);">
                    <%= p.getEspecie() %> • <%= p.getPorte() %> • <%= p.getStatus() %>
                    <span class="badge badge-peach" style="margin-left: 0.35rem; padding: 0.1rem 0.5rem; font-size: 0.75rem;">TOPSIS</span>
                  </div>
                </div>
              </div>

              <div style="display: flex; gap: 0.5rem;">
                <a class="btn btn-auto" style="padding: 0.45rem 0.9rem; font-size: 0.86rem;" href="<%= request.getContextPath() %>/detalhes-pet?id=<%= p.getIdPet() %>">Ver</a>
                <a class="btn btn-secondary btn-auto" style="padding: 0.45rem 0.9rem; font-size: 0.86rem;" href="<%= request.getContextPath() %>/cadastro-pet?id=<%= p.getIdPet() %>">Editar</a>
              </div>
            </div>
          <% } %>
        </div>
      <% } %>
    </section>
  </main>
</body>
</html>
