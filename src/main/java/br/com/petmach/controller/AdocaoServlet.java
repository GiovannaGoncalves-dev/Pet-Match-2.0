package br.com.petmach.controller;

import br.com.petmach.dao.PetDAO;
import br.com.petmach.dao.SolicitacaoDAO;
import br.com.petmach.model.Pet;
import br.com.petmach.model.SolicitacaoAdocao;
import br.com.petmach.model.Usuario;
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
 * Servlet responsável pelo fluxo de adoção (envio de solicitação pelo adotante
 * e transição de status Disponível -> Em Triagem -> Adotado pelo anunciante).
 */
@WebServlet(name = "AdocaoServlet", urlPatterns = {"/adocao", "/painel-protetor"})
public class AdocaoServlet extends HttpServlet {

    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();
    private final PetDAO petDAO = new PetDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        Usuario usuario = obterUsuarioLogado(req, resp);
        if (usuario == null) {
            return;
        }

        if (!usuario.isAnunciante()) {
            resp.sendRedirect(req.getContextPath() + "/recomendacoes");
            return;
        }

        try {
            List<Pet> meusPets = petDAO.listarPorAnunciante(usuario.getId());
            List<SolicitacaoAdocao> solicitacoes = solicitacaoDAO.listarPorAnunciante(usuario.getId());
            req.setAttribute("meusPets", meusPets);
            req.setAttribute("solicitacoes", solicitacoes);
            req.getRequestDispatcher("/painel-protetor.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Erro ao carregar painel do protetor.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        Usuario usuario = obterUsuarioLogado(req, resp);
        if (usuario == null) {
            return;
        }

        String acao = obterTexto(req.getParameter("acao"), "solicitar");
        if ("solicitar".equalsIgnoreCase(acao)) {
            processarSolicitacaoAdotante(req, resp, usuario);
            return;
        }

        processarDecisaoAnunciante(req, resp, usuario, acao);
    }

    private void processarSolicitacaoAdotante(
        HttpServletRequest req,
        HttpServletResponse resp,
        Usuario usuario
    ) throws IOException, ServletException {

        if (!usuario.isAdotante()) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int idPet = parseIntSeguro(req.getParameter("idPet"), 0);
        if (idPet <= 0) {
            resp.sendRedirect(req.getContextPath() + "/recomendacoes");
            return;
        }

        try {
            Pet pet = petDAO.buscarPorId(idPet);
            if (pet == null || "Adotado".equalsIgnoreCase(pet.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/detalhes-pet?id=" + idPet + "&msg=indisponivel");
                return;
            }

            if (solicitacaoDAO.jaSolicitou(idPet, usuario.getId())) {
                resp.sendRedirect(req.getContextPath() + "/detalhes-pet?id=" + idPet + "&msg=ja_solicitado");
                return;
            }

            SolicitacaoAdocao solicitacao = new SolicitacaoAdocao();
            solicitacao.setIdPet(idPet);
            solicitacao.setIdAdotante(usuario.getId());
            solicitacao.setTipoMoradia(obterTexto(req.getParameter("tipoMoradia"), "Apartamento"));
            solicitacao.setPossuiOutrosAnimais(req.getParameter("possuiOutrosAnimais") != null);
            solicitacao.setMensagemInteresse(obterTexto(req.getParameter("mensagemInteresse"), ""));
            solicitacao.setStatusSolicitacao(SolicitacaoAdocao.STATUS_EM_TRIAGEM);

            solicitacaoDAO.criar(solicitacao);
            petDAO.atualizarStatus(idPet, "Em Triagem");

            resp.sendRedirect(req.getContextPath() + "/detalhes-pet?id=" + idPet + "&msg=solicitado");
        } catch (SQLException e) {
            throw new ServletException("Erro ao registrar solicitação de adoção.", e);
        }
    }

    private void processarDecisaoAnunciante(
        HttpServletRequest req,
        HttpServletResponse resp,
        Usuario usuario,
        String acao
    ) throws IOException, ServletException {

        if (!usuario.isAnunciante()) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        int idSolicitacao = parseIntSeguro(req.getParameter("idSolicitacao"), 0);
        if (idSolicitacao <= 0) {
            resp.sendRedirect(req.getContextPath() + "/painel-protetor");
            return;
        }

        String novoStatusSolicitacao;
        String novoStatusPet;
        if ("aprovar".equalsIgnoreCase(acao)) {
            novoStatusSolicitacao = SolicitacaoAdocao.STATUS_APROVADA;
            novoStatusPet = "Adotado";
        } else if ("recusar".equalsIgnoreCase(acao)) {
            novoStatusSolicitacao = SolicitacaoAdocao.STATUS_RECUSADA;
            novoStatusPet = "Disponível";
        } else {
            novoStatusSolicitacao = SolicitacaoAdocao.STATUS_EM_TRIAGEM;
            novoStatusPet = "Em Triagem";
        }

        try {
            SolicitacaoAdocao sol = solicitacaoDAO.buscarPorId(idSolicitacao);
            if (sol != null && solicitacaoDAO.atualizarStatus(idSolicitacao, usuario.getId(), novoStatusSolicitacao)) {
                if (!("Recusada".equalsIgnoreCase(novoStatusSolicitacao)
                    && "Adotado".equalsIgnoreCase(sol.getStatusPet()))) {
                    petDAO.atualizarStatus(sol.getIdPet(), novoStatusPet);
                }
            }
            resp.sendRedirect(req.getContextPath() + "/painel-protetor?msg=status_atualizado");
        } catch (SQLException e) {
            throw new ServletException("Erro ao atualizar status da solicitação.", e);
        }
    }

    private Usuario obterUsuarioLogado(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

        HttpSession session = req.getSession(false);
        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogado") : null;
        if (usuario == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        return usuario;
    }

    private int parseIntSeguro(String valor, int padrao) {
        try {
            return (valor != null && !valor.isBlank()) ? Integer.parseInt(valor.trim()) : padrao;
        } catch (NumberFormatException e) {
            return padrao;
        }
    }

    private String obterTexto(String valor, String padrao) {
        return (valor != null && !valor.isBlank()) ? valor.trim() : padrao;
    }
}
