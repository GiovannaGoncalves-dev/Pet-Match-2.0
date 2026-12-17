<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.dao.PerfilPreferenciaDAO, br.com.petmach.dao.SolicitacaoDAO, br.com.petmach.model.PerfilPreferencia, br.com.petmach.model.SolicitacaoAdocao, br.com.petmach.model.Usuario, java.net.URLEncoder, java.nio.charset.StandardCharsets, java.util.List" %>
<%
    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    if (usuarioLogado == null || !usuarioLogado.isAdotante()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    List<SolicitacaoAdocao> minhasSolicitacoes = List.of();
    PerfilPreferencia perfil = null;
    String erro = null;

    try {
        minhasSolicitacoes = new SolicitacaoDAO().listarPorAdotante(usuarioLogado.getId());
        perfil = new PerfilPreferenciaDAO().buscarPorAdotante(usuarioLogado.getId());
    } catch (Exception e) {
        erro = "Erro ao carregar seus dados: " + e.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Painel do Adotante — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <a href="<%= request.getContextPath() %>/questionario-perfil">Meu Perfil TOPSIS</a>
      <a href="<%= request.getContextPath() %>/painel-adotante.jsp">Minhas Adoções</a>
      <a href="<%= request.getContextPath() %>/logout">Sair</a>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <div style="display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap;">
        <div>
          <h1>Olá, <%= usuarioLogado.getNome() %></h1>
          <p class="subtitle" style="margin-bottom: 0;">
            Acompanhe suas solicitações de adoção e fale diretamente com os responsáveis via WhatsApp.
          </p>
        </div>
        <a class="btn" style="width: auto; text-decoration: none;" href="<%= request.getContextPath() %>/recomendacoes">Ver vitrine ranqueada</a>
      </div>

      <% if (erro != null) { %>
        <div class="alert alert-error" style="margin-top: 1rem;"><%= erro %></div>
      <% } %>

      <h2 class="section-title">Minhas Solicitações de Adoção (<%= minhasSolicitacoes.size() %>)</h2>
      <% if (minhasSolicitacoes.isEmpty()) { %>
        <p style="color: var(--muted);">
          Você ainda não enviou nenhuma solicitação de adoção. Explore a <a href="<%= request.getContextPath() %>/recomendacoes">vitrine</a> e escolha um pet!
        </p>
      <% } else { %>
        <div style="display: flex; flex-direction: column; gap: 0.9rem;">
          <% for (SolicitacaoAdocao s : minhasSolicitacoes) {
               String statusSol = s.getStatusSolicitacao() != null ? s.getStatusSolicitacao() : "Enviada";
               String badgeClasse = "badge";
               if ("Recusada".equalsIgnoreCase(statusSol)) {
                   badgeClasse = "badge badge-danger";
               } else if ("Em Triagem".equalsIgnoreCase(statusSol) || "Em Análise".equalsIgnoreCase(statusSol)) {
                   badgeClasse = "badge badge-warning";
               }

               String telLimpo = s.getWhatsappAnunciante() != null
                   ? s.getWhatsappAnunciante().replaceAll("\\D", "")
                   : "";
               if (!telLimpo.isEmpty() && !telLimpo.startsWith("55")) {
                   telLimpo = "55" + telLimpo;
               }
               String textoWhats = URLEncoder.encode(
                   "Olá " + s.getNomeAnunciante() + "! Sou " + usuarioLogado.getNome()
                       + " e enviei uma solicitação de adoção para o(a) " + s.getNomePet() + " pelo PetMatch.",
                   StandardCharsets.UTF_8
               );
               String linkWhats = !telLimpo.isEmpty() ? "https://wa.me/" + telLimpo + "?text=" + textoWhats : null;
          %>
            <div class="criteria-item" style="display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap;">
              <div style="flex: 1; min-width: 240px;">
                <strong style="font-size: 1rem;"><%= s.getNomePet() %> (<%= s.getEspeciePet() %>)</strong>
                <span>Responsável: <%= s.getNomeAnunciante() %> • Enviada em <%= s.getDataSolicitacao() %></span>
                <div class="badge-group" style="margin: 0.5rem 0 0;">
                  <span class="<%= badgeClasse %>">Solicitação: <%= statusSol %></span>
                  <span class="badge badge-muted">Pet: <%= s.getStatusPet() %></span>
                </div>
              </div>

              <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                <a class="btn" style="width: auto; padding: 0.5rem 0.85rem; font-size: 0.88rem; text-decoration: none;" href="<%= request.getContextPath() %>/detalhes-pet?id=<%= s.getIdPet() %>">Ver pet</a>
                <% if (linkWhats != null) { %>
                  <a class="btn btn-whatsapp" style="width: auto; padding: 0.5rem 0.85rem; font-size: 0.88rem; text-decoration: none;" href="<%= linkWhats %>" target="_blank" rel="noopener noreferrer">Contato WhatsApp</a>
                <% } %>
              </div>
            </div>
          <% } %>
        </div>
      <% } %>

      <h2 class="section-title">Meu Perfil TOPSIS</h2>
      <% if (perfil == null) { %>
        <p style="color: var(--muted);">Você ainda não preencheu o questionário de compatibilidade.</p>
        <a class="btn" style="display: inline-block; width: auto; margin-top: 0.75rem; text-decoration: none;" href="<%= request.getContextPath() %>/questionario-perfil">Responder questionário agora</a>
      <% } else { %>
        <div class="criteria-list">
          <div class="criteria-item"><span>Espécie preferida</span><strong><%= perfil.getEspeciePreferida() != null ? perfil.getEspeciePreferida() : "Qualquer" %></strong></div>
          <div class="criteria-item"><span>Moradia</span><strong><%= perfil.getTipoMoradia() %></strong></div>
          <div class="criteria-item"><span>Porte / Energia alvo</span><strong><%= perfil.getPreferenciaPorte() %> / <%= perfil.getPreferenciaEnergia() %></strong></div>
        </div>
        <a class="btn btn-secondary" style="display: inline-block; width: auto; margin-top: 1rem; text-decoration: none;" href="<%= request.getContextPath() %>/questionario-perfil">Ajustar preferências</a>
      <% } %>
    </section>
  </main>
</body>
</html>
