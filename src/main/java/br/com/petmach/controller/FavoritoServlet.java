package br.com.petmach.controller;

import br.com.petmach.dao.FavoritoDAO;
import br.com.petmach.model.Usuario;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Servlet responsável por favoritar/desfavoritar pets via requisição assíncrona (JSON)
 * e direcionar para a vitrine filtrada por favoritos.
 */
@WebServlet(name = "FavoritoServlet", urlPatterns = {"/favoritos"})
public class FavoritoServlet extends HttpServlet {

    private final FavoritoDAO favoritoDAO = new FavoritoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        resp.sendRedirect(req.getContextPath() + "/recomendacoes?filtro=favoritos");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

        resp.setContentType("application/json; charset=UTF-8");
        HttpSession session = req.getSession(false);
        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogado") : null;

        if (usuario == null || !usuario.isAdotante()) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.getWriter().write("{\"erro\":\"Faça login como adotante para favoritar pets.\"}");
            return;
        }

        int idPet;
        try {
            idPet = Integer.parseInt(req.getParameter("idPet"));
        } catch (NumberFormatException e) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.getWriter().write("{\"erro\":\"ID de pet inválido.\"}");
            return;
        }

        try {
            boolean favorito = favoritoDAO.alternar(usuario.getId(), idPet);
            int total = favoritoDAO.listarIdsFavoritos(usuario.getId()).size();
            resp.getWriter().write("{\"favorito\":" + favorito + ",\"total\":" + total + "}");
        } catch (SQLException e) {
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"erro\":\"Erro ao atualizar favorito.\"}");
        }
    }
}
