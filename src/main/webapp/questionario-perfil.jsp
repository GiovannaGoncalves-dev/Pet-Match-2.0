<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.model.PerfilPreferencia, br.com.petmach.model.Usuario" %>
<%
    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    if (usuarioLogado == null || !usuarioLogado.isAdotante()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    PerfilPreferencia perfil = (PerfilPreferencia) request.getAttribute("perfil");
    if (perfil == null) {
        perfil = new PerfilPreferencia();
    }
    String erro = (String) request.getAttribute("erro");

    int pPorte = (int) Math.max(1, Math.min(5, Math.round(perfil.getPesoPorte() * 15)));
    int pEnergia = (int) Math.max(1, Math.min(5, Math.round(perfil.getPesoEnergia() * 15)));
    int pSoc = (int) Math.max(1, Math.min(5, Math.round(perfil.getPesoSociabilidade() * 15)));
    int pIndep = (int) Math.max(1, Math.min(5, Math.round(perfil.getPesoIndependencia() * 15)));
    int pCusto = (int) Math.max(1, Math.min(5, Math.round(perfil.getPesoCusto() * 15)));
    int pSaude = (int) Math.max(1, Math.min(5, Math.round(perfil.getPesoSaude() * 15)));
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Questionário de Compatibilidade — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <a href="<%= request.getContextPath() %>/favoritos">Favoritos</a>
      <a href="<%= request.getContextPath() %>/painel-adotante.jsp">Solicitações</a>
      <a class="active" href="<%= request.getContextPath() %>/questionario-perfil">Teste TOPSIS</a>
      <span class="user-pill"><%= usuarioLogado.getNome() %></span>
      <a class="nav-logout" href="<%= request.getContextPath() %>/logout">Sair</a>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <h1>Questionário de Compatibilidade (TOPSIS)</h1>
      <p class="subtitle">
        Informe sua rotina e o peso de cada critério (1 = Pouco importante .. 5 = Muito importante) para ranquear os pets ideais para você.
      </p>

      <% if (erro != null) { %>
        <div class="alert alert-error"><%= erro %></div>
      <% } %>

      <form action="<%= request.getContextPath() %>/questionario-perfil" method="post">
        <h2 class="section-title" style="border-top: none; margin-top: 0; padding-top: 0;">Seu Perfil e Preferências</h2>

        <div class="form-grid">
          <div class="slider-card">
            <label for="especiePreferida">Espécie preferida</label>
            <select id="especiePreferida" name="especiePreferida" style="width: 100%; padding: 0.55rem 0.75rem; border: 1px solid var(--border); border-radius: 8px; background: #fff;">
              <option value="" <%= perfil.getEspeciePreferida() == null ? "selected" : "" %>>Qualquer espécie</option>
              <option value="Cachorro" <%= "Cachorro".equalsIgnoreCase(perfil.getEspeciePreferida()) ? "selected" : "" %>>Cachorro</option>
              <option value="Gato" <%= "Gato".equalsIgnoreCase(perfil.getEspeciePreferida()) ? "selected" : "" %>>Gato</option>
            </select>
          </div>

          <div class="slider-card">
            <label for="tipoMoradia">Tipo de moradia *</label>
            <select id="tipoMoradia" name="tipoMoradia" required style="width: 100%; padding: 0.55rem 0.75rem; border: 1px solid var(--border); border-radius: 8px; background: #fff;">
              <option value="Apartamento" <%= "Apartamento".equals(perfil.getTipoMoradia()) ? "selected" : "" %>>Apartamento</option>
              <option value="Casa sem quintal" <%= "Casa sem quintal".equals(perfil.getTipoMoradia()) ? "selected" : "" %>>Casa sem quintal</option>
              <option value="Casa com quintal" <%= "Casa com quintal".equals(perfil.getTipoMoradia()) ? "selected" : "" %>>Casa com quintal</option>
            </select>
          </div>

          <div class="slider-card">
            <label for="preferenciaPorte">Porte ideal (1=Mini .. 5=Gigante)</label>
            <div class="slider-row">
              <span class="slider-value" id="valPorte"><%= perfil.getPreferenciaPorte() %></span>
              <input id="preferenciaPorte" name="preferenciaPorte" type="range" min="1" max="5" value="<%= perfil.getPreferenciaPorte() %>" data-target="valPorte" data-label="lblPorte" data-kind="porte" />
            </div>
            <div class="slider-scale"><span id="lblPorte"></span><span>1–5</span></div>
          </div>

          <div class="slider-card">
            <label for="preferenciaEnergia">Energia ideal (1=Calmo .. 5=Agitado)</label>
            <div class="slider-row">
              <span class="slider-value" id="valEnergia"><%= perfil.getPreferenciaEnergia() %></span>
              <input id="preferenciaEnergia" name="preferenciaEnergia" type="range" min="1" max="5" value="<%= perfil.getPreferenciaEnergia() %>" data-target="valEnergia" data-label="lblEnergia" data-kind="energia" />
            </div>
            <div class="slider-scale"><span id="lblEnergia"></span><span>1–5</span></div>
          </div>
        </div>

        <div class="checkbox-row">
          <label><input type="checkbox" name="possuiOutrosAnimais" <%= perfil.isPossuiOutrosAnimais() ? "checked" : "" %> /> Possuo outros animais</label>
          <label><input type="checkbox" name="possuiCriancas" <%= perfil.isPossuiCriancas() ? "checked" : "" %> /> Possuo crianças em casa</label>
          <label><input type="checkbox" name="aceitaNecessidadesEspeciais" <%= perfil.isAceitaNecessidadesEspeciais() ? "checked" : "" %> /> Aceito pets com necessidades especiais</label>
        </div>

        <h2 class="section-title">Importância dos Critérios (Vetor de Pesos W)</h2>
        <p class="subtitle" style="margin-bottom: 0.9rem;">Defina o quanto cada aspecto importa na sua escolha (1 a 5).</p>

        <div class="form-grid" style="grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); margin-bottom: 1.5rem;">
          <div class="slider-card">
            <label for="pesoPorte">Peso — Porte</label>
            <div class="slider-row">
              <span class="slider-value" id="valPPorte"><%= pPorte %></span>
              <input id="pesoPorte" name="pesoPorte" type="range" min="1" max="5" value="<%= pPorte %>" data-target="valPPorte" data-label="lblPPorte" data-kind="peso" />
            </div>
            <div class="slider-scale"><span id="lblPPorte"></span><span>1–5</span></div>
          </div>

          <div class="slider-card tone-mint">
            <label for="pesoEnergia">Peso — Energia</label>
            <div class="slider-row">
              <span class="slider-value" id="valPEnergia"><%= pEnergia %></span>
              <input id="pesoEnergia" name="pesoEnergia" type="range" min="1" max="5" value="<%= pEnergia %>" data-target="valPEnergia" data-label="lblPEnergia" data-kind="peso" />
            </div>
            <div class="slider-scale"><span id="lblPEnergia"></span><span>1–5</span></div>
          </div>

          <div class="slider-card">
            <label for="pesoSociabilidade">Peso — Sociabilidade</label>
            <div class="slider-row">
              <span class="slider-value" id="valPSoc"><%= pSoc %></span>
              <input id="pesoSociabilidade" name="pesoSociabilidade" type="range" min="1" max="5" value="<%= pSoc %>" data-target="valPSoc" data-label="lblPSoc" data-kind="peso" />
            </div>
            <div class="slider-scale"><span id="lblPSoc"></span><span>1–5</span></div>
          </div>

          <div class="slider-card tone-mint">
            <label for="pesoIndependencia">Peso — Independência</label>
            <div class="slider-row">
              <span class="slider-value" id="valPIndep"><%= pIndep %></span>
              <input id="pesoIndependencia" name="pesoIndependencia" type="range" min="1" max="5" value="<%= pIndep %>" data-target="valPIndep" data-label="lblPIndep" data-kind="peso" />
            </div>
            <div class="slider-scale"><span id="lblPIndep"></span><span>1–5</span></div>
          </div>

          <div class="slider-card">
            <label for="pesoCusto">Peso — Baixo Custo</label>
            <div class="slider-row">
              <span class="slider-value" id="valPCusto"><%= pCusto %></span>
              <input id="pesoCusto" name="pesoCusto" type="range" min="1" max="5" value="<%= pCusto %>" data-target="valPCusto" data-label="lblPCusto" data-kind="peso" />
            </div>
            <div class="slider-scale"><span id="lblPCusto"></span><span>1–5</span></div>
          </div>

          <div class="slider-card tone-mint">
            <label for="pesoSaude">Peso — Prontidão Clínica / Saúde</label>
            <div class="slider-row">
              <span class="slider-value" id="valPSaude"><%= pSaude %></span>
              <input id="pesoSaude" name="pesoSaude" type="range" min="1" max="5" value="<%= pSaude %>" data-target="valPSaude" data-label="lblPSaude" data-kind="peso" />
            </div>
            <div class="slider-scale"><span id="lblPSaude"></span><span>1–5</span></div>
          </div>
        </div>

        <button class="btn" type="submit">Salvar perfil e calcular ranking TOPSIS</button>
      </form>
    </section>
  </main>

  <script>
    (function () {
      const textos = {
        peso: ["", "Muito baixo", "Baixo", "Moderado", "Alto", "Muito alto"],
        porte: ["", "Mini", "Pequeno", "Médio", "Grande", "Gigante"],
        energia: ["", "Muito calmo", "Calmo-Moderado", "Equilibrado", "Ativo", "Muito agitado"]
      };
      document.querySelectorAll('input[type="range"][data-target]').forEach((input) => {
        const update = () => {
          const v = Number(input.value);
          document.getElementById(input.dataset.target).textContent = v;
          const lbl = document.getElementById(input.dataset.label);
          if (lbl && textos[input.dataset.kind]) {
            lbl.textContent = textos[input.dataset.kind][v] || "";
          }
        };
        input.addEventListener("input", update);
        update();
      });
    })();
  </script>
</body>
</html>
