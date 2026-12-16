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
  <title>Questionário de Preferências — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/recomendacoes">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/recomendacoes">Vitrine</a>
      <a href="<%= request.getContextPath() %>/painel-adotante.jsp">Minhas Adoções</a>
      <a href="<%= request.getContextPath() %>/logout">Sair</a>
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
        <div class="form-grid">
          <div class="form-group">
            <label for="especiePreferida">Espécie preferida</label>
            <select id="especiePreferida" name="especiePreferida">
              <option value="" <%= perfil.getEspeciePreferida() == null ? "selected" : "" %>>Qualquer espécie</option>
              <option value="Cachorro" <%= "Cachorro".equalsIgnoreCase(perfil.getEspeciePreferida()) ? "selected" : "" %>>Cachorro</option>
              <option value="Gato" <%= "Gato".equalsIgnoreCase(perfil.getEspeciePreferida()) ? "selected" : "" %>>Gato</option>
            </select>
          </div>

          <div class="form-group">
            <label for="tipoMoradia">Tipo de moradia *</label>
            <select id="tipoMoradia" name="tipoMoradia" required>
              <option value="Apartamento" <%= "Apartamento".equals(perfil.getTipoMoradia()) ? "selected" : "" %>>Apartamento</option>
              <option value="Casa sem quintal" <%= "Casa sem quintal".equals(perfil.getTipoMoradia()) ? "selected" : "" %>>Casa sem quintal</option>
              <option value="Casa com quintal" <%= "Casa com quintal".equals(perfil.getTipoMoradia()) ? "selected" : "" %>>Casa com quintal</option>
            </select>
          </div>

          <div class="form-group">
            <label for="preferenciaPorte">Porte ideal (1=Mini .. 5=Gigante)</label>
            <select id="preferenciaPorte" name="preferenciaPorte">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= perfil.getPreferenciaPorte() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="preferenciaEnergia">Energia ideal (1=Calmo .. 5=Agitado)</label>
            <select id="preferenciaEnergia" name="preferenciaEnergia">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= perfil.getPreferenciaEnergia() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>
        </div>

        <div class="checkbox-row">
          <label><input type="checkbox" name="possuiOutrosAnimais" <%= perfil.isPossuiOutrosAnimais() ? "checked" : "" %> /> Possuo outros animais</label>
          <label><input type="checkbox" name="possuiCriancas" <%= perfil.isPossuiCriancas() ? "checked" : "" %> /> Possuo crianças em casa</label>
          <label><input type="checkbox" name="aceitaNecessidadesEspeciais" <%= perfil.isAceitaNecessidadesEspeciais() ? "checked" : "" %> /> Aceito pets com necessidades especiais</label>
        </div>

        <h2 class="section-title">Importância dos Critérios (Vetor de Pesos W)</h2>
        <div class="form-grid">
          <div class="form-group">
            <label for="pesoPorte">Peso — Porte (1 a 5)</label>
            <select id="pesoPorte" name="pesoPorte">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pPorte == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="pesoEnergia">Peso — Energia (1 a 5)</label>
            <select id="pesoEnergia" name="pesoEnergia">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pEnergia == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="pesoSociabilidade">Peso — Sociabilidade (1 a 5)</label>
            <select id="pesoSociabilidade" name="pesoSociabilidade">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pSoc == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="pesoIndependencia">Peso — Independência (1 a 5)</label>
            <select id="pesoIndependencia" name="pesoIndependencia">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pIndep == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="pesoCusto">Peso — Baixo Custo (1 a 5)</label>
            <select id="pesoCusto" name="pesoCusto">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pCusto == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="pesoSaude">Peso — Prontidão Clínica / Saúde (1 a 5)</label>
            <select id="pesoSaude" name="pesoSaude">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pSaude == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>
        </div>

        <button class="btn" type="submit">Salvar perfil e calcular ranking TOPSIS</button>
      </form>
    </section>
  </main>
</body>
</html>
