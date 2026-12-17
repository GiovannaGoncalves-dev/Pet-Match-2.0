<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="br.com.petmach.model.Pet, br.com.petmach.model.Usuario" %>
<%
    Usuario usuarioLogado = (Usuario) session.getAttribute("usuarioLogado");
    if (usuarioLogado == null || !usuarioLogado.isAnunciante()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }

    Pet pet = (Pet) request.getAttribute("pet");
    boolean editando = (pet != null && pet.getIdPet() > 0);
    if (pet == null) {
        pet = new Pet();
        pet.setCidade(usuarioLogado.getCidade() != null ? usuarioLogado.getCidade() : "");
    }
    String erro = (String) request.getAttribute("erro");
%>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title><%= editando ? "Editar Pet" : "Cadastrar Pet" %> — PetMatch</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/style.css?v=20261217" />
</head>
<body>
  <header class="topbar">
    <a class="brand" href="<%= request.getContextPath() %>/index.jsp">🐾 PetMatch</a>
    <nav class="nav-links">
      <a href="<%= request.getContextPath() %>/pets">Vitrine</a>
      <a href="<%= request.getContextPath() %>/logout">Sair</a>
    </nav>
  </header>

  <main class="page-wrapper">
    <section class="card">
      <h1><%= editando ? "Editar Animal" : "Cadastrar Novo Animal" %></h1>
      <p class="subtitle">
        Preencha os dados descritivos e os critérios numéricos (1 a 5) usados pelo algoritmo TOPSIS.
      </p>

      <% if (erro != null) { %>
        <div class="alert alert-error"><%= erro %></div>
      <% } %>

      <form action="<%= request.getContextPath() %>/cadastro-pet" method="post" enctype="multipart/form-data">
        <input type="hidden" name="idPet" value="<%= pet.getIdPet() %>" />

        <div class="form-grid">
          <div class="form-group">
            <label for="nome">Nome do pet *</label>
            <input id="nome" name="nome" type="text" required value="<%= pet.getNome() != null ? pet.getNome() : "" %>" placeholder="Ex.: Thor" />
          </div>

          <div class="form-group">
            <label for="especie">Espécie *</label>
            <select id="especie" name="especie" required>
              <option value="Cachorro" <%= "Cachorro".equals(pet.getEspecie()) ? "selected" : "" %>>Cachorro</option>
              <option value="Gato" <%= "Gato".equals(pet.getEspecie()) ? "selected" : "" %>>Gato</option>
              <option value="Outro" <%= "Outro".equals(pet.getEspecie()) ? "selected" : "" %>>Outro</option>
            </select>
          </div>

          <div class="form-group">
            <label for="porte">Porte *</label>
            <select id="porte" name="porte" required>
              <option value="Pequeno" <%= "Pequeno".equals(pet.getPorte()) ? "selected" : "" %>>Pequeno</option>
              <option value="Médio" <%= "Médio".equals(pet.getPorte()) ? "selected" : "" %>>Médio</option>
              <option value="Grande" <%= "Grande".equals(pet.getPorte()) ? "selected" : "" %>>Grande</option>
            </select>
          </div>

          <div class="form-group">
            <label for="sexo">Sexo *</label>
            <select id="sexo" name="sexo" required>
              <option value="Macho" <%= "Macho".equals(pet.getSexo()) ? "selected" : "" %>>Macho</option>
              <option value="Fêmea" <%= "Fêmea".equals(pet.getSexo()) ? "selected" : "" %>>Fêmea</option>
            </select>
          </div>

          <div class="form-group">
            <label for="idade">Idade aproximada</label>
            <input id="idade" name="idade" type="text" value="<%= pet.getIdade() != null ? pet.getIdade() : "" %>" placeholder="Ex.: 2 anos, Filhote" />
          </div>

          <div class="form-group">
            <label for="cidade">Cidade *</label>
            <input id="cidade" name="cidade" type="text" required value="<%= pet.getCidade() != null ? pet.getCidade() : "" %>" placeholder="Ex.: São Paulo" />
          </div>
        </div>

        <div class="form-grid">
          <div class="form-group">
            <label for="temperamento">Temperamento</label>
            <input id="temperamento" name="temperamento" type="text" value="<%= pet.getTemperamento() != null ? pet.getTemperamento() : "" %>" placeholder="Ex.: Dócil, brincalhão" />
          </div>

          <div class="form-group">
            <label for="necessidadesEspeciais">Necessidades especiais</label>
            <input id="necessidadesEspeciais" name="necessidadesEspeciais" type="text" value="<%= pet.getNecessidadesEspeciais() != null ? pet.getNecessidadesEspeciais() : "" %>" placeholder="Deixe vazio se não possuir" />
          </div>
        </div>

        <div class="form-grid">
          <div class="form-group">
            <label for="foto">Foto do pet (JPG, PNG, WEBP, GIF)</label>
            <input id="foto" name="foto" type="file" accept=".jpg,.jpeg,.png,.webp,.gif" />
          </div>

          <div class="form-group">
            <label for="fotoUrl">Ou URL externa da foto</label>
            <input id="fotoUrl" name="fotoUrl" type="text" value="<%= pet.getFotoUrl() != null ? pet.getFotoUrl() : "" %>" placeholder="https://..." />
          </div>
        </div>

        <div class="form-group">
          <label for="historiaResgate">História do resgate</label>
          <textarea id="historiaResgate" name="historiaResgate" rows="3" placeholder="Conte um pouco sobre o resgate e a rotina do animal..."><%= pet.getHistoriaResgate() != null ? pet.getHistoriaResgate() : "" %></textarea>
        </div>

        <div class="checkbox-row">
          <label><input type="checkbox" name="vacinado" <%= pet.isVacinado() ? "checked" : "" %> /> Vacinado</label>
          <label><input type="checkbox" name="castrado" <%= pet.isCastrado() ? "checked" : "" %> /> Castrado</label>
          <label><input type="checkbox" name="vermifugado" <%= pet.isVermifugado() ? "checked" : "" %> /> Vermifugado</label>
        </div>

        <h2 class="section-title">Critérios Numéricos para o Método TOPSIS (escala 1 a 5)</h2>
        <div class="form-grid">
          <div class="form-group">
            <label for="escalaPorte">Escala de Porte (1=Mini .. 5=Gigante)</label>
            <select id="escalaPorte" name="escalaPorte">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pet.getEscalaPorte() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="nivelEnergia">Nível de Energia (1=Calmo .. 5=Agitado)</label>
            <select id="nivelEnergia" name="nivelEnergia">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pet.getNivelEnergia() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="sociabilidade">Sociabilidade (1=Reservado .. 5=Muito sociável)</label>
            <select id="sociabilidade" name="sociabilidade">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pet.getSociabilidade() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="independencia">Independência (1=Dependente .. 5=Independente)</label>
            <select id="independencia" name="independencia">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pet.getIndependencia() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>

          <div class="form-group">
            <label for="custoManutencao">Custo Mensal (1=Baixo .. 5=Alto)</label>
            <select id="custoManutencao" name="custoManutencao">
              <% for (int i = 1; i <= 5; i++) { %>
                <option value="<%= i %>" <%= pet.getCustoManutencao() == i ? "selected" : "" %>><%= i %></option>
              <% } %>
            </select>
          </div>
        </div>

        <button class="btn" type="submit"><%= editando ? "Salvar alterações" : "Cadastrar animal" %></button>
      </form>
    </section>
  </main>
</body>
</html>
