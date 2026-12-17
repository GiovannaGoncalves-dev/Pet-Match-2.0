package br.com.petmach.controller;

import br.com.petmach.dao.FavoritoDAO;
import br.com.petmach.dao.PerfilPreferenciaDAO;
import br.com.petmach.dao.PetDAO;
import br.com.petmach.dao.SolicitacaoDAO;
import br.com.petmach.model.PerfilPreferencia;
import br.com.petmach.model.Pet;
import br.com.petmach.model.PetRanqueado;
import br.com.petmach.model.Usuario;
import br.com.petmach.service.TopsisService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Servlet responsável pelo questionário de preferências do adotante
 * e pela geração da vitrine ranqueada via algoritmo TOPSIS.
 */
@WebServlet(name = "RecomendacaoServlet", urlPatterns = {"/recomendacoes", "/questionario-perfil"})
public class RecomendacaoServlet extends HttpServlet {

    private final PerfilPreferenciaDAO perfilDAO = new PerfilPreferenciaDAO();
    private final PetDAO petDAO = new PetDAO();
    private final FavoritoDAO favoritoDAO = new FavoritoDAO();
    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();
    private final TopsisService topsisService = new TopsisService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        String path = req.getServletPath();
        if ("/questionario-perfil".equals(path)) {
            exibirQuestionario(req, resp);
            return;
        }

        exibirVitrineRanqueada(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        Usuario adotante = obterAdotanteLogado(req, resp);
        if (adotante == null) {
            return;
        }

        PerfilPreferencia perfil = montarPerfilDaRequisicao(req, adotante.getId());
        try {
            perfilDAO.salvarOuAtualizar(perfil);
            resp.sendRedirect(req.getContextPath() + "/recomendacoes?msg=perfil_salvo");
        } catch (SQLException e) {
            req.setAttribute("erro", "Erro ao salvar preferências: " + e.getMessage());
            req.setAttribute("perfil", perfil);
            req.getRequestDispatcher("/questionario-perfil.jsp").forward(req, resp);
        }
    }

    private void exibirQuestionario(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        Usuario adotante = obterAdotanteLogado(req, resp);
        if (adotante == null) {
            return;
        }

        try {
            PerfilPreferencia perfil = perfilDAO.buscarPorAdotante(adotante.getId());
            if (perfil == null) {
                perfil = new PerfilPreferencia();
                perfil.setIdAdotante(adotante.getId());
            }
            req.setAttribute("perfil", perfil);
            req.getRequestDispatcher("/questionario-perfil.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Erro ao carregar perfil de preferências.", e);
        }
    }

    private void exibirVitrineRanqueada(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        try {
            List<Pet> vitrinePets = petDAO.listarParaVitrine();
            HttpSession session = req.getSession(false);
            Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogado") : null;

            if (usuario != null && usuario.isAdotante()) {
                req.setAttribute("idsFavoritos", favoritoDAO.listarIdsFavoritos(usuario.getId()));
                req.setAttribute("statusSolicitacoesAdotante", solicitacaoDAO.mapearStatusPorAdotante(usuario.getId()));
                PerfilPreferencia perfil = perfilDAO.buscarPorAdotante(usuario.getId());
                if (perfil != null) {
                    List<PetRanqueado> apenasRanqueados = topsisService.ranquear(vitrinePets, perfil);
                    perfilDAO.salvarHistoricoRanking(usuario.getId(), apenasRanqueados);

                    List<PetRanqueado> vitrineCompleta = topsisService.ranquearVitrineCompleta(vitrinePets, perfil);
                    req.setAttribute("ranking", vitrineCompleta);
                    req.setAttribute("perfil", perfil);
                } else {
                    req.setAttribute("pets", vitrinePets);
                    req.setAttribute("perfilAusente", Boolean.TRUE);
                }
            } else {
                req.setAttribute("pets", vitrinePets);
            }

            req.getRequestDispatcher("/index.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Erro ao gerar recomendações TOPSIS.", e);
        }
    }

    private PerfilPreferencia montarPerfilDaRequisicao(HttpServletRequest req, int idAdotante) {
        PerfilPreferencia perfil = new PerfilPreferencia();
        perfil.setIdAdotante(idAdotante);

        String especie = req.getParameter("especiePreferida");
        perfil.setEspeciePreferida((especie != null && !especie.isBlank()) ? especie.trim() : null);

        String moradia = req.getParameter("tipoMoradia");
        perfil.setTipoMoradia((moradia != null && !moradia.isBlank()) ? moradia.trim() : "Apartamento");

        perfil.setPossuiOutrosAnimais(req.getParameter("possuiOutrosAnimais") != null);
        perfil.setPossuiCriancas(req.getParameter("possuiCriancas") != null);
        perfil.setAceitaNecessidadesEspeciais(req.getParameter("aceitaNecessidadesEspeciais") != null);

        perfil.setPreferenciaPorte(parseEscala(req.getParameter("preferenciaPorte"), 3));
        perfil.setPreferenciaEnergia(parseEscala(req.getParameter("preferenciaEnergia"), 3));

        double[] pesosBrutos = {
            parsePeso(req.getParameter("pesoPorte"), 3),
            parsePeso(req.getParameter("pesoEnergia"), 3),
            parsePeso(req.getParameter("pesoSociabilidade"), 3),
            parsePeso(req.getParameter("pesoIndependencia"), 2),
            parsePeso(req.getParameter("pesoCusto"), 2),
            parsePeso(req.getParameter("pesoSaude"), 2)
        };

        perfil.setPesoPorte(pesosBrutos[0]);
        perfil.setPesoEnergia(pesosBrutos[1]);
        perfil.setPesoSociabilidade(pesosBrutos[2]);
        perfil.setPesoIndependencia(pesosBrutos[3]);
        perfil.setPesoCusto(pesosBrutos[4]);
        perfil.setPesoSaude(pesosBrutos[5]);

        double[] normalizados = perfil.getVetorPesosNormalizado();
        perfil.setPesoPorte(arredondar(normalizados[0]));
        perfil.setPesoEnergia(arredondar(normalizados[1]));
        perfil.setPesoSociabilidade(arredondar(normalizados[2]));
        perfil.setPesoIndependencia(arredondar(normalizados[3]));
        perfil.setPesoCusto(arredondar(normalizados[4]));
        perfil.setPesoSaude(arredondar(normalizados[5]));

        return perfil;
    }

    private Usuario obterAdotanteLogado(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

        HttpSession session = req.getSession(false);
        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogado") : null;
        if (usuario == null || !usuario.isAdotante()) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        return usuario;
    }

    private int parseEscala(String valor, int padrao) {
        try {
            int parsed = (valor != null && !valor.isBlank()) ? Integer.parseInt(valor.trim()) : padrao;
            return Math.max(1, Math.min(5, parsed));
        } catch (NumberFormatException e) {
            return padrao;
        }
    }

    private double parsePeso(String valor, double padrao) {
        try {
            double parsed = (valor != null && !valor.isBlank()) ? Double.parseDouble(valor.trim()) : padrao;
            return Math.max(0.0, parsed);
        } catch (NumberFormatException e) {
            return padrao;
        }
    }

    private double arredondar(double valor) {
        return Math.round(valor * 100.0) / 100.0;
    }
}
