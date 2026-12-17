package br.com.petmach.controller;

import br.com.petmach.dao.UsuarioDAO;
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
 * Servlet responsável pela autenticação (login, cadastro e logout)
 * diferenciando os perfis de Adotante e Protetor/ONG/Empresa.
 */
@WebServlet(name = "AuthServlet", urlPatterns = {"/auth", "/login", "/cadastro", "/logout"})
public class AuthServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        String path = req.getServletPath();
        String acao = req.getParameter("acao");

        if ("/logout".equals(path) || "logout".equalsIgnoreCase(acao)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/login?msg=logout");
            return;
        }

        if ("/cadastro".equals(path) || "cadastro".equalsIgnoreCase(acao)) {
            req.getRequestDispatcher("/cadastro.jsp").forward(req, resp);
            return;
        }

        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String acao = req.getParameter("acao");

        if ("cadastrar".equalsIgnoreCase(acao)) {
            processarCadastro(req, resp);
        } else {
            processarLogin(req, resp);
        }
    }

    private void processarLogin(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        String papel = obterTexto(req.getParameter("papel"), Usuario.PAPEL_ADOTANTE);
        String email = obterTexto(req.getParameter("email"), "");
        String senha = obterTexto(req.getParameter("senha"), "");

        if (email.isEmpty() || senha.isEmpty()) {
            req.setAttribute("erro", "Informe e-mail e senha para entrar.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        try {
            Usuario usuario = usuarioDAO.autenticar(email, senha, papel);
            if (usuario == null) {
                req.setAttribute("erro", "E-mail, senha ou perfil inválidos.");
                req.setAttribute("emailInformado", email);
                req.setAttribute("papelSelecionado", papel);
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession session = req.getSession(true);
            session.setAttribute("usuarioLogado", usuario);

            if (usuario.isAnunciante()) {
                resp.sendRedirect(req.getContextPath() + "/painel-protetor.jsp");
            } else {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
            }
        } catch (SQLException e) {
            req.setAttribute("erro", "Erro ao acessar o banco de dados: " + e.getMessage());
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private void processarCadastro(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        String papel = obterTexto(req.getParameter("papel"), Usuario.PAPEL_ADOTANTE);
        String nome = obterTexto(req.getParameter("nome"), "");
        String email = obterTexto(req.getParameter("email"), "");
        String senha = obterTexto(req.getParameter("senha"), "");
        String telefone = obterTexto(req.getParameter("telefone"), "");
        String cidade = obterTexto(req.getParameter("cidade"), "");

        if (nome.isEmpty() || email.isEmpty() || senha.isEmpty() || telefone.isEmpty() || cidade.isEmpty()) {
            req.setAttribute("erro", "Preencha todos os campos obrigatórios.");
            req.getRequestDispatcher("/cadastro.jsp").forward(req, resp);
            return;
        }

        try {
            if (usuarioDAO.emailJaCadastrado(email, papel)) {
                req.setAttribute("erro", "Este e-mail já está cadastrado para o perfil selecionado.");
                req.getRequestDispatcher("/cadastro.jsp").forward(req, resp);
                return;
            }

            Usuario novo = new Usuario();
            novo.setPapel(papel);
            novo.setNome(nome);
            novo.setEmail(email);
            novo.setSenha(senha);
            novo.setTelefone(telefone);
            novo.setCidade(cidade);

            if (Usuario.PAPEL_ANUNCIANTE.equalsIgnoreCase(papel)) {
                novo.setTipoPerfil(obterTexto(req.getParameter("tipoPerfil"), "Protetor"));
                novo.setChavePix(obterTexto(req.getParameter("chavePix"), null));
                novo.setRedeSocial(obterTexto(req.getParameter("redeSocial"), null));
            } else {
                novo.setTipoPreferido(obterTexto(req.getParameter("tipoPreferido"), null));
            }

            usuarioDAO.cadastrar(novo);
            resp.sendRedirect(req.getContextPath() + "/login?msg=cadastrado");
        } catch (SQLException e) {
            req.setAttribute("erro", "Erro ao realizar cadastro: " + e.getMessage());
            req.getRequestDispatcher("/cadastro.jsp").forward(req, resp);
        }
    }

    private String obterTexto(String valor, String padrao) {
        if (valor == null) {
            return padrao;
        }
        String limpo = valor.trim();
        return limpo.isEmpty() ? padrao : limpo;
    }
}
