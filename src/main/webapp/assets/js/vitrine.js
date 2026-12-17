/**
 * Controle dinâmico da vitrine PetMatch:
 * - Busca e filtros combináveis em tempo real
 * - Ordenação dinâmica (compatibilidade, recentes, alfabética)
 * - Favoritar/desfavoritar via fetch assíncrono
 * - Modal Quick View de detalhes e solicitação direta de adoção
 * - Notificações Toast
 */
(function () {
  const grid = document.getElementById("petGrid");
  if (!grid) return;

  const cards = Array.from(grid.querySelectorAll(".pet-card"));
  const buscaInput = document.getElementById("buscaPet");
  const filtroEspecie = document.getElementById("filtroEspecie");
  const filtroPorte = document.getElementById("filtroPorte");
  const filtroSexo = document.getElementById("filtroSexo");
  const filtroIdade = document.getElementById("filtroIdade");
  const filtroFavoritos = document.getElementById("filtroFavoritos");
  const ordenacaoSelect = document.getElementById("ordenacaoVitrine");
  const btnLimpar = document.getElementById("btnLimparFiltros");
  const contadorEl = document.getElementById("contadorResultados");
  const vazioEl = document.getElementById("estadoVazio");

  const contextPath = grid.dataset.contextPath || "";

  // ---------- Toast de feedback visual ----------
  function mostrarToast(mensagem, tipo = "success") {
    let container = document.getElementById("toastContainer");
    if (!container) {
      container = document.createElement("div");
      container.id = "toastContainer";
      container.className = "toast-container";
      document.body.appendChild(container);
    }

    const toast = document.createElement("div");
    toast.className = "toast toast-" + tipo;
    toast.textContent = mensagem;
    container.appendChild(toast);

    requestAnimationFrame(() => toast.classList.add("show"));
    setTimeout(() => {
      toast.classList.remove("show");
      setTimeout(() => toast.remove(), 250);
    }, 3200);
  }
  window.mostrarToast = mostrarToast;

  // ---------- Filtros e ordenação em tempo real ----------
  function normalizar(texto) {
    return (texto || "")
      .toLowerCase()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "");
  }

  function correspondeIdade(idadePet, filtro) {
    if (!filtro) return true;
    const norm = normalizar(idadePet);
    if (filtro === "filhote") {
      return norm.includes("filhote") || norm.includes("mes") || norm.startsWith("1 ano");
    }
    if (filtro === "adulto") {
      return !norm.includes("filhote") && !norm.includes("mes");
    }
    return true;
  }

  function aplicarFiltrosEOrdenacao() {
    const termo = normalizar(buscaInput ? buscaInput.value.trim() : "");
    const esp = filtroEspecie ? filtroEspecie.value : "";
    const porte = filtroPorte ? filtroPorte.value : "";
    const sexo = filtroSexo ? filtroSexo.value : "";
    const idade = filtroIdade ? filtroIdade.value : "";
    const soFav = filtroFavoritos ? filtroFavoritos.checked : false;
    const ordem = ordenacaoSelect ? ordenacaoSelect.value : "compatibilidade";

    const visiveis = [];

    cards.forEach((card) => {
      const textoBusca = normalizar(
        card.dataset.nome +
          " " +
          card.dataset.especie +
          " " +
          card.dataset.cidade +
          " " +
          card.dataset.temperamento
      );
      const okBusca = !termo || textoBusca.includes(termo);
      const okEsp = !esp || card.dataset.especie === esp;
      const okPorte = !porte || card.dataset.porte === porte;
      const okSexo = !sexo || card.dataset.sexo === sexo;
      const okIdade = correspondeIdade(card.dataset.idade, idade);
      const okFav = !soFav || card.dataset.favorito === "true";

      const mostrar = okBusca && okEsp && okPorte && okSexo && okIdade && okFav;
      card.classList.toggle("hidden", !mostrar);
      if (mostrar) visiveis.push(card);
    });

    visiveis.sort((a, b) => {
      if (ordem === "alfabetica") {
        return a.dataset.nome.localeCompare(b.dataset.nome, "pt-BR");
      }
      if (ordem === "recentes") {
        return Number(b.dataset.id) - Number(a.dataset.id);
      }
      // Ordenação padrão: maior score TOPSIS (ranqueados primeiro, depois por ID desc)
      const rankA = Number(a.dataset.rank || 0);
      const rankB = Number(b.dataset.rank || 0);
      if (rankA > 0 && rankB === 0) return -1;
      if (rankB > 0 && rankA === 0) return 1;
      if (rankA > 0 && rankB > 0) {
        return Number(b.dataset.score || 0) - Number(a.dataset.score || 0);
      }
      return Number(b.dataset.id) - Number(a.dataset.id);
    });

    visiveis.forEach((card) => grid.appendChild(card));

    if (contadorEl) {
      contadorEl.textContent = "Exibindo " + visiveis.length + " de " + cards.length + " pets";
    }
    if (vazioEl) {
      vazioEl.classList.toggle("hidden", visiveis.length > 0);
    }
  }

  [buscaInput, filtroEspecie, filtroPorte, filtroSexo, filtroIdade, filtroFavoritos, ordenacaoSelect]
    .filter(Boolean)
    .forEach((el) => {
      const evento = el.tagName === "INPUT" && el.type === "text" ? "input" : "change";
      el.addEventListener(evento, aplicarFiltrosEOrdenacao);
    });

  if (btnLimpar) {
    btnLimpar.addEventListener("click", () => {
      if (buscaInput) buscaInput.value = "";
      if (filtroEspecie) filtroEspecie.value = "";
      if (filtroPorte) filtroPorte.value = "";
      if (filtroSexo) filtroSexo.value = "";
      if (filtroIdade) filtroIdade.value = "";
      if (filtroFavoritos) filtroFavoritos.checked = false;
      aplicarFiltrosEOrdenacao();
    });
  }

  // Ativa ?filtro=favoritos quando vier pelo link "Meus Favoritos"
  const params = new URLSearchParams(window.location.search);
  if (params.get("filtro") === "favoritos" && filtroFavoritos) {
    filtroFavoritos.checked = true;
  }
  aplicarFiltrosEOrdenacao();

  // ---------- Favoritar via fetch assíncrono ----------
  grid.addEventListener("click", async (e) => {
    const favBtn = e.target.closest(".btn-fav");
    if (favBtn) {
      e.stopPropagation();
      const card = favBtn.closest(".pet-card");
      const idPet = card.dataset.id;

      try {
        const resp = await fetch(contextPath + "/favoritos", {
          method: "POST",
          headers: { "Content-Type": "application/x-www-form-urlencoded" },
          body: "idPet=" + encodeURIComponent(idPet),
        });
        const data = await resp.json();
        if (!resp.ok) {
          mostrarToast(data.erro || "Faça login como adotante para favoritar.", "error");
          return;
        }
        card.dataset.favorito = data.favorito ? "true" : "false";
        favBtn.classList.toggle("favorited", data.favorito);
        favBtn.setAttribute("aria-pressed", data.favorito ? "true" : "false");
        favBtn.textContent = data.favorito ? "♥" : "♡";
        mostrarToast(
          data.favorito ? card.dataset.nome + " salvo nos favoritos!" : card.dataset.nome + " removido dos favoritos."
        );
        aplicarFiltrosEOrdenacao();
      } catch (err) {
        mostrarToast("Erro ao salvar favorito.", "error");
      }
      return;
    }

    const trigger = e.target.closest(".btn-quick-view, .pet-card-clickable");
    if (trigger) {
      const card = trigger.closest(".pet-card");
      if (card) abrirModalPet(card);
    }
  });

  // ---------- Modal Quick View ----------
  const modal = document.getElementById("petQuickViewModal");
  const modalClose = document.getElementById("modalCloseBtn");

  function abrirModalPet(card) {
    if (!modal) return;
    const d = card.dataset;

    const fotoEl = document.getElementById("modalPetFoto");
    const placeholderEl = document.getElementById("modalPetPlaceholder");
    if (d.foto) {
      fotoEl.src = d.foto;
      fotoEl.alt = d.nome;
      fotoEl.classList.remove("hidden");
      placeholderEl.classList.add("hidden");
    } else {
      fotoEl.classList.add("hidden");
      placeholderEl.classList.remove("hidden");
    }

    document.getElementById("modalPetNome").textContent = d.nome;
    document.getElementById("modalPetMeta").textContent =
      [d.especie, d.porte, d.sexo, d.idade, d.cidade].filter(Boolean).join(" • ");

    const matchBadge = document.getElementById("modalPetMatch");
    if (Number(d.rank) > 0) {
      matchBadge.textContent =
        (Number(d.rank) === 1 ? "Top Match • " : "") + Math.round(Number(d.score)) + "% compatível";
      matchBadge.classList.remove("hidden");
    } else {
      matchBadge.classList.add("hidden");
    }

    const totalSol = Number(d.solicitacoes || 0);
    document.getElementById("modalPetStatus").textContent =
      totalSol > 0
        ? "Disponível • " + totalSol + (totalSol === 1 ? " solicitação" : " solicitações")
        : "Disponível";
    document.getElementById("modalPetVac").textContent = d.vacinado === "true" ? "Vacinado" : "Não vacinado";
    document.getElementById("modalPetCas").textContent = d.castrado === "true" ? "Castrado" : "Não castrado";
    document.getElementById("modalPetVerm").textContent = d.vermifugado === "true" ? "Vermifugado" : "Não vermifugado";

    document.getElementById("modalPetTemp").textContent = d.temperamento || "Não informado";
    document.getElementById("modalPetNec").textContent = d.necessidades || "Nenhuma";
    document.getElementById("modalPetHistoria").textContent = d.historia || "Sem história cadastrada.";
    document.getElementById("modalPetAnunciante").textContent = d.anunciante || "Protetor";

    const linkDetalhes = document.getElementById("modalLinkDetalhes");
    if (linkDetalhes) linkDetalhes.href = contextPath + "/detalhes-pet?id=" + d.id;

    const whatsBtn = document.getElementById("modalWhatsBtn");
    if (whatsBtn) {
      const limpo = (d.whatsapp || "").replace(/\D/g, "");
      if (limpo) {
        const tel = limpo.startsWith("55") ? limpo : "55" + limpo;
        whatsBtn.href = "https://wa.me/" + tel;
        whatsBtn.classList.remove("hidden");
      } else {
        whatsBtn.classList.add("hidden");
      }
    }

    const inputIdPet = document.getElementById("modalIdPet");
    if (inputIdPet) inputIdPet.value = d.id;

    modal.classList.add("open");
    modal.setAttribute("aria-hidden", "false");
    document.body.style.overflow = "hidden";
  }

  function fecharModalPet() {
    if (!modal) return;
    modal.classList.remove("open");
    modal.setAttribute("aria-hidden", "true");
    document.body.style.overflow = "";
  }

  if (modalClose) modalClose.addEventListener("click", fecharModalPet);
  if (modal) {
    modal.addEventListener("click", (e) => {
      if (e.target === modal) fecharModalPet();
    });
  }
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && modal && modal.classList.contains("open")) {
      fecharModalPet();
    }
  });
})();
