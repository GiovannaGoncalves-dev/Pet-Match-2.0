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
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <a href="<%= request.getContextPath() %>/cadastro-pet">Cadastrar pet</a>
      <a href="<%= request.getContextPath() %>/logout">Sair</a>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <div style="display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap;">
        <div>
          <h1>Painel de <%= usuarioLogado.getNome() %></h1>
          <p class="subtitle" style="margin-bottom: 0;">
            Gerencie suas solicitações de adoção e os animais cadastrados (<%= usuarioLogado.getTipoPerfil() != null ? usuarioLogado.getTipoPerfil() : "Anunciante" %>).
          </p>
        </div>
        <a class="btn" style="width: auto; text-decoration: none;" href="<%= request.getContextPath() %>/cadastro-pet">+ Cadastrar novo animal</a>
      </div>

      <% if ("status_atualizado".equals(msg)) { %>
        <div class="alert alert-success" style="margin-top: 1rem;">Status da solicitação e do animal atualizado com sucesso!</div>
      <% } %>
      <% if (erro != null) { %>
        <div class="alert alert-error" style="margin-top: 1rem;"><%= erro %></div>
      <% } %>

      <h2 class="section-title">Solicitações de Adoção Recebidas (<%= solicitacoes.size() %>)</h2>
      <% if (solicitacoes.isEmpty()) { %>
        <p style="color: var(--muted);">Nenhuma solicitação de adoção recebida até o momento.</p>
      <% } else { %>
        <div style="display: flex; flex-direction: column; gap: 0.9rem;">
          <% for (SolicitacaoAdocao s : solicitacoes) { %>
            <div class="criteria-item" style="display: flex; justify-content: space-between; align-items: flex-start; gap: 1rem; flex-wrap: wrap;">
              <div style="flex: 1; min-width: 240px;">
                <strong style="font-size: 1rem;">
                  <%= s.getNomePet() %> (<%= s.getEspeciePet() %>) — Status do pet: <%= s.getStatusPet() %>
                </strong>
                <span style="margin-top: 0.2rem;">
                  Interessado: <strong><%= s.getNomeAdotante() %></strong> • <%= s.getCidadeAdotante() %> • Tel: <%= s.getTelefoneAdotante() %>
                </span>
                <span>
                  Moradia: <%= s.getTipoMoradia() %> • Outros animais: <%= s.isPossuiOutrosAnimais() ? "Sim" : "Não" %> • Data: <%= s.getDataSolicitacao() %>
                </span>
                <% if (s.getMensagemInteresse() != null && !s.getMensagemInteresse().isBlank()) { %>
                  <p style="margin-top: 0.4rem; font-size: 0.9rem;">"<%= s.getMensagemInteresse() %>"</p>
                <% } %>
                <div class="badge-group" style="margin: 0.5rem 0 0;">
                  <span class="badge">Solicitação: <%= s.getStatusSolicitacao() %></span>
                </div>
              </div>

              <div style="display: flex; gap: 0.5rem; flex-wrap: wrap;">
                <% if (!"Aprovada".equalsIgnoreCase(s.getStatusSolicitacao()) && !"Recusada".equalsIgnoreCase(s.getStatusSolicitacao())) { %>
                  <form action="<%= request.getContextPath() %>/adocao" method="post">
                    <input type="hidden" name="idSolicitacao" value="<%= s.getIdSolicitacao() %>" />
                    <input type="hidden" name="acao" value="triagem" />
                    <button class="btn" style="width: auto; padding: 0.45rem 0.75rem; font-size: 0.85rem; background: #0284c7;" type="submit">Em Triagem</button>
                  </form>
                  <form action="<%= request.getContextPath() %>/adocao" method="post">
                    <input type="hidden" name="idSolicitacao" value="<%= s.getIdSolicitacao() %>" />
                    <input type="hidden" name="acao" value="aprovar" />
                    <button class="btn" style="width: auto; padding: 0.45rem 0.75rem; font-size: 0.85rem;" type="submit">Aprovar</button>
                  </form>
                  <form action="<%= request.getContextPath() %>/adocao" method="post">
                    <input type="hidden" name="idSolicitacao" value="<%= s.getIdSolicitacao() %>" />
                    <input type="hidden" name="acao" value="recusar" />
                    <button class="btn btn-secondary" style="width: auto; padding: 0.45rem 0.75rem; font-size: 0.85rem;" type="submit">Recusar</button>
                  </form>
                <% } %>
              </div>
            </div>
          <% } %>
        </div>
      <% } %>

      <h2 class="section-title">Meus Animais Cadastrados (<%= meusPets.size() %>)</h2>
      <% if (meusPets.isEmpty()) { %>
        <p style="color: var(--muted);">Você ainda não cadastrou nenhum animal.</p>
      <% } else { %>
        <div class="criteria-list">
          <% for (Pet p : meusPets) { %>
            <div class="criteria-item">
              <strong style="display: block; margin-bottom: 0.25rem;"><%= p.getNome() %></strong>
              <span><%= p.getEspecie() %> • <%= p.getPorte() %> • <%= p.getStatus() %></span>
              <div style="display: flex; gap: 0.5rem; margin-top: 0.65rem;">
                <a class="btn" style="padding: 0.45rem 0.7rem; font-size: 0.85rem; text-align: center; text-decoration: none;" href="<%= request.getContextPath() %>/detalhes-pet?id=<%= p.getIdPet() %>">Ver</a>
                <a class="btn btn-secondary" style="padding: 0.45rem 0.7rem; font-size: 0.85rem; text-align: center; text-decoration: none;" href="<%= request.getContextPath() %>/cadastro-pet?id=<%= p.getIdPet() %>">Editar</a>
              </div>
            </div>
          <% } %>
        </div>
      <% } %>
    </section>
  </main>
</body>
</html>
