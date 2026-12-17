<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.dao.FavoritoDAO, br.com.petmach.dao.PerfilPreferenciaDAO, br.com.petmach.dao.PetDAO, br.com.petmach.dao.SolicitacaoDAO, br.com.petmach.model.PerfilPreferencia, br.com.petmach.model.Pet, br.com.petmach.model.PetRanqueado, br.com.petmach.model.Usuario, br.com.petmach.service.TopsisService, java.util.Collections, java.util.List, java.util.Map, java.util.Set" %>
<%!
    private String esc(String valor) {
        if (valor == null) return "";
        return valor
            .replace("&", "&amp;")
            .replace("\"", "&quot;")
            .replace("<", "&lt;")
            .replace(">", "&gt;");
    }
%>
<%
    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    @SuppressWarnings("unchecked")
    List<PetRanqueado> ranking = (List<PetRanqueado>) request.getAttribute("ranking");
    @SuppressWarnings("unchecked")
    List<Pet> pets = (List<Pet>) request.getAttribute("pets");
    @SuppressWarnings("unchecked")
    Set<Integer> idsFavoritos = (Set<Integer>) request.getAttribute("idsFavoritos");
    @SuppressWarnings("unchecked")
    Map<Integer, String> statusSolicitacoesAdotante = (Map<Integer, String>) request.getAttribute("statusSolicitacoesAdotante");
    Boolean perfilAusente = (Boolean) request.getAttribute("perfilAusente");

    if (ranking == null && pets == null) {
        try {
            List<Pet> vitrinePets = new PetDAO().listarParaVitrine();
            if (usuarioLogado != null && usuarioLogado.isAdotante()) {
                idsFavoritos = new FavoritoDAO().listarIdsFavoritos(usuarioLogado.getId());
                statusSolicitacoesAdotante = new SolicitacaoDAO().mapearStatusPorAdotante(usuarioLogado.getId());
                PerfilPreferencia perfil = new PerfilPreferenciaDAO().buscarPorAdotante(usuarioLogado.getId());
                if (perfil != null) {
                    ranking = new TopsisService().ranquearVitrineCompleta(vitrinePets, perfil);
                } else {
                    pets = vitrinePets;
                    perfilAusente = Boolean.TRUE;
                }
            } else {
                pets = vitrinePets;
            }
        } catch (Exception e) {
            request.setAttribute("erro", "Erro ao carregar vitrine: " + e.getMessage());
        }
    }

    if (idsFavoritos == null) {
        idsFavoritos = Collections.emptySet();
    }
    if (statusSolicitacoesAdotante == null) {
        statusSolicitacoesAdotante = Collections.emptyMap();
    }

    List<PetRanqueado> itensVitrine;
    boolean temRankingAtivo = (ranking != null);
    if (ranking != null) {
        itensVitrine = ranking;
    } else if (pets != null) {
        itensVitrine = new TopsisService().ranquearVitrineCompleta(pets, null);
    } else {
        itensVitrine = Collections.emptyList();
    }

    String msg = request.getParameter("msg");
    String erro = (String) request.getAttribute("erro");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>PetMatch — Vitrine de Adoção</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a class="active" href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <% if (usuarioLogado != null) { %>
        <% if (usuarioLogado.isAdotante()) { %>
          <a href="<%= request.getContextPath() %>/favoritos">Favoritos</a>
          <a href="<%= request.getContextPath() %>/painel-adotante.jsp">Solicitações</a>
          <a href="<%= request.getContextPath() %>/questionario-perfil">Teste TOPSIS</a>
        <% } else { %>
          <a href="<%= request.getContextPath() %>/painel-protetor">Meu Painel</a>
          <a href="<%= request.getContextPath() %>/cadastro-pet">Cadastrar pet</a>
        <% } %>
        <span class="user-pill"><%= esc(usuarioLogado.getNome()) %></span>
        <a class="nav-logout" href="<%= request.getContextPath() %>/logout">Sair</a>
      <% } else { %>
        <a href="<%= request.getContextPath() %>/login">Entrar</a>
        <a class="btn btn-auto" style="padding: 0.45rem 0.9rem; font-size: 0.88rem;" href="<%= request.getContextPath() %>/cadastro">Criar conta</a>
      <% } %>
    </nav>
  </header>

  <main class="page-wrapper vitrine-wrapper">
    <!-- Hero Banner da vitrine -->
    <section class="hero-banner">
      <div>
        <div class="hero-title-row">
          <h1><%= temRankingAtivo ? "Pets recomendados para você" : "Encontre seu novo companheiro" %></h1>
          <span class="badge badge-peach">Algoritmo TOPSIS</span>
        </div>
        <p>
          <%= temRankingAtivo
              ? "Ordenados pela maior compatibilidade com o seu perfil TOPSIS."
              : "Explore os animais disponíveis para adoção responsável." %>
        </p>
      </div>
      <% if (usuarioLogado != null && usuarioLogado.isAdotante()) { %>
        <a class="btn btn-secondary btn-auto" href="<%= request.getContextPath() %>/questionario-perfil">
          <%= temRankingAtivo ? "Refazer teste TOPSIS" : "Fazer teste de compatibilidade" %>
        </a>
      <% } %>
    </section>

    <% if ("perfil_salvo".equals(msg)) { %>
      <div class="alert alert-success">Preferências atualizadas! A vitrine foi reordenada para você.</div>
    <% } %>

    <% if (erro != null) { %>
      <div class="alert alert-error"><%= esc(erro) %></div>
    <% } %>

    <!-- Barra de busca e filtros enxuta -->
    <section class="filter-bar" aria-label="Filtros da vitrine">
      <input id="buscaPet" type="text" placeholder="Buscar por nome, cidade ou temperamento..." aria-label="Buscar pet" />
      <select id="filtroEspecie" aria-label="Filtrar por espécie">
        <option value="">Espécie: Todas</option>
        <option value="Cachorro">Cachorro</option>
        <option value="Gato">Gato</option>
        <option value="Outro">Outro</option>
      </select>
      <select id="filtroPorte" aria-label="Filtrar por porte">
        <option value="">Porte: Todos</option>
        <option value="Pequeno">Pequeno</option>
        <option value="Médio">Médio</option>
        <option value="Grande">Grande</option>
      </select>
      <select id="ordenacaoVitrine" aria-label="Ordenar vitrine">
        <option value="compatibilidade" <%= temRankingAtivo ? "selected" : "" %>>Mais compatíveis</option>
        <option value="recentes" <%= !temRankingAtivo ? "selected" : "" %>>Mais recentes</option>
        <option value="alfabetica">Nome (A–Z)</option>
      </select>

      <% if (usuarioLogado != null && usuarioLogado.isAdotante()) { %>
        <label class="fav-chip">
          <input type="checkbox" id="filtroFavoritos" /> ♥ Favoritos
        </label>
      <% } %>
      <button type="button" id="btnLimparFiltros" class="btn-link">Limpar</button>
    </section>

    <div class="vitrine-meta">
      <span id="contadorResultados" class="results-count"></span>
    </div>

    <!-- Grid de cards direto no fundo da página para maior respiro visual -->
    <div id="petGrid" class="pet-grid clean-grid" data-context-path="<%= request.getContextPath() %>">
      <% for (PetRanqueado item : itensVitrine) {
           Pet p = item.getPet();
           String fotoSrc = (p.getFotoUrl() != null && !p.getFotoUrl().isBlank())
               ? (p.getFotoUrl().startsWith("http") ? p.getFotoUrl() : request.getContextPath() + "/" + p.getFotoUrl())
               : "";
           boolean ehFavorito = idsFavoritos.contains(p.getIdPet());
           int totalSol = p.getTotalSolicitacoes();
      %>
        <article class="pet-card"
          data-id="<%= p.getIdPet() %>"
          data-nome="<%= esc(p.getNome()) %>"
          data-especie="<%= esc(p.getEspecie()) %>"
          data-porte="<%= esc(p.getPorte()) %>"
          data-sexo="<%= esc(p.getSexo()) %>"
          data-idade="<%= esc(p.getIdade()) %>"
          data-cidade="<%= esc(p.getCidade()) %>"
          data-temperamento="<%= esc(p.getTemperamento()) %>"
          data-historia="<%= esc(p.getHistoriaResgate()) %>"
          data-foto="<%= esc(fotoSrc) %>"
          data-status="<%= esc(p.getStatus()) %>"
          data-solicitacoes="<%= totalSol %>"
          data-vacinado="<%= p.isVacinado() %>"
          data-castrado="<%= p.isCastrado() %>"
          data-vermifugado="<%= p.isVermifugado() %>"
          data-necessidades="<%= esc(p.getNecessidadesEspeciais()) %>"
          data-anunciante="<%= esc(p.getNomeAnunciante()) %>"
          data-whatsapp="<%= esc(p.getWhatsappAnunciante()) %>"
          data-score="<%= item.getPercentualMatch() %>"
          data-rank="<%= item.getPosicaoRanking() %>"
          data-favorito="<%= ehFavorito %>">

          <div class="pet-card-media pet-card-clickable">
            <% if (!fotoSrc.isEmpty()) { %>
              <img class="pet-photo" src="<%= esc(fotoSrc) %>" alt="Foto de <%= esc(p.getNome()) %>" />
            <% } else { %>
              <div class="pet-photo-placeholder">Sem foto</div>
            <% } %>

            <% if (item.getPosicaoRanking() == 1) { %>
              <span class="match-overlay match-top">★ Top Match • <%= String.format("%.0f%%", item.getPercentualMatch()) %></span>
            <% } else if (item.getPosicaoRanking() > 1) { %>
              <span class="match-overlay"><%= String.format("%.0f%%", item.getPercentualMatch()) %> compatível</span>
            <% } %>

            <% if (usuarioLogado != null && usuarioLogado.isAdotante()) { %>
              <button type="button"
                class="btn-fav <%= ehFavorito ? "favorited" : "" %>"
                aria-label="Favoritar <%= esc(p.getNome()) %>"
                aria-pressed="<%= ehFavorito %>"><%= ehFavorito ? "♥" : "♡" %></button>
            <% } %>
          </div>

          <div class="pet-card-body">
            <div class="pet-card-title pet-card-clickable">
              <strong><%= esc(p.getNome()) %></strong>
              <%
                String meuStatus = statusSolicitacoesAdotante.get(p.getIdPet());
                if (meuStatus != null) {
                    String solBadge = "badge";
                    if ("Recusada".equalsIgnoreCase(meuStatus)) {
                        solBadge = "badge badge-danger";
                    } else if ("Em Triagem".equalsIgnoreCase(meuStatus) || "Em Análise".equalsIgnoreCase(meuStatus)) {
                        solBadge = "badge badge-warning";
                    }
              %>
                <span class="<%= solBadge %>"><%= esc(meuStatus) %></span>
              <% } else if (totalSol > 0) { %>
                <span class="badge badge-peach"><%= totalSol %> <%= totalSol == 1 ? "solicitação" : "solicitações" %></span>
              <% } %>
            </div>

            <p class="pet-info-line">
              <%= esc(p.getEspecie()) %> • <%= esc(p.getPorte()) %><%= (p.getIdade() != null && !p.getIdade().isBlank()) ? " • " + esc(p.getIdade()) : "" %>
            </p>
            <p class="pet-city-line"><%= esc(p.getCidade()) %></p>

            <div class="pet-card-actions">
              <button type="button" class="btn btn-outline btn-quick-view">Ver detalhes</button>
            </div>
          </div>
        </article>
      <% } %>
    </div>

    <div id="estadoVazio" class="empty-state hidden">
      <p>Nenhum pet encontrado com os filtros selecionados.</p>
    </div>
  </main>

  <!-- Modal Quick View -->
  <div id="petQuickViewModal" class="modal-backdrop" aria-hidden="true" role="dialog" aria-modal="true">
    <div class="modal-dialog">
      <button type="button" id="modalCloseBtn" class="modal-close" aria-label="Fechar modal">&times;</button>

      <div class="modal-grid">
        <div>
          <img id="modalPetFoto" class="pet-photo hidden" src="" alt="" />
          <div id="modalPetPlaceholder" class="pet-photo-placeholder hidden">Sem foto</div>
        </div>

        <div>
          <div style="display: flex; align-items: center; gap: 0.6rem; flex-wrap: wrap;">
            <h2 id="modalPetNome" style="color: var(--primary); margin: 0;"></h2>
            <span id="modalPetMatch" class="match-badge hidden"></span>
          </div>
          <p id="modalPetMeta" class="subtitle" style="margin: 0.35rem 0 0.75rem;"></p>

          <div class="badge-group">
            <span id="modalPetStatus" class="badge"></span>
            <span id="modalPetVac" class="badge"></span>
            <span id="modalPetCas" class="badge"></span>
            <span id="modalPetVerm" class="badge"></span>
          </div>

          <p><strong>Temperamento:</strong> <span id="modalPetTemp"></span></p>
          <p><strong>Requisitos / Necessidades:</strong> <span id="modalPetNec"></span></p>
          <p style="margin-top: 0.5rem;"><strong>História:</strong> <span id="modalPetHistoria"></span></p>
          <p style="margin-top: 0.5rem; color: var(--muted);"><strong>Responsável:</strong> <span id="modalPetAnunciante"></span></p>

          <div style="display: flex; gap: 0.6rem; flex-wrap: wrap; margin-top: 1rem;">
            <a id="modalLinkDetalhes" class="btn btn-secondary btn-auto" href="#">Página completa</a>
            <a id="modalWhatsBtn" class="btn btn-whatsapp btn-auto hidden" href="#" target="_blank" rel="noopener noreferrer">WhatsApp</a>
          </div>
        </div>
      </div>

      <% if (usuarioLogado != null && usuarioLogado.isAdotante()) { %>
        <div style="border-top: 1px solid var(--border); margin-top: 1.25rem; padding-top: 1rem;">
          <h3 style="font-size: 1rem; color: var(--primary); margin-bottom: 0.75rem;">Solicitar Adoção</h3>
          <form action="<%= request.getContextPath() %>/adocao" method="post">
            <input type="hidden" name="acao" value="solicitar" />
            <input type="hidden" id="modalIdPet" name="idPet" value="" />
            <div class="form-grid">
              <div class="form-group">
                <label for="modalMoradia">Tipo de moradia</label>
                <select id="modalMoradia" name="tipoMoradia" required>
                  <option value="Apartamento">Apartamento</option>
                  <option value="Casa sem quintal">Casa sem quintal</option>
                  <option value="Casa com quintal">Casa com quintal</option>
                </select>
              </div>
              <div class="form-group" style="justify-content: flex-end;">
                <label style="display: flex; align-items: center; gap: 0.45rem; cursor: pointer;">
                  <input type="checkbox" name="possuiOutrosAnimais" /> Possuo outros animais
                </label>
              </div>
            </div>
            <div class="form-group">
              <label for="modalMensagem">Mensagem para o responsável</label>
              <textarea id="modalMensagem" name="mensagemInteresse" rows="2" required placeholder="Conte sobre sua rotina e por que deseja adotar..."></textarea>
            </div>
            <button type="submit" class="btn">Enviar solicitação de adoção</button>
          </form>
        </div>
      <% } %>
    </div>
  </div>

  <script src="<%= request.getContextPath() %>/assets/js/vitrine.js"></script>
</body>
</html>
