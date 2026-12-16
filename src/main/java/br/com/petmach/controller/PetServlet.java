package br.com.petmach.controller;

import br.com.petmach.dao.PetDAO;
import br.com.petmach.model.Pet;
import br.com.petmach.model.Usuario;
import br.com.petmach.util.UploadUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Servlet responsável pelo CRUD de pets, upload de foto e exibição de detalhes.
 */
@WebServlet(name = "PetServlet", urlPatterns = {"/pets", "/cadastro-pet", "/detalhes-pet"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB em memória antes de gravar em disco temporário
    maxFileSize = 5 * 1024 * 1024,        // 5 MB por arquivo
    maxRequestSize = 10 * 1024 * 1024     // 10 MB por requisição
)
public class PetServlet extends HttpServlet {

    private final PetDAO petDAO = new PetDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        String path = req.getServletPath();

        if ("/detalhes-pet".equals(path)) {
            exibirDetalhes(req, resp);
            return;
        }

        if ("/cadastro-pet".equals(path)) {
            exibirFormularioCadastro(req, resp);
            return;
        }

        listarPets(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        Usuario usuario = obterAnuncianteLogado(req, resp);
        if (usuario == null) {
            return;
        }

        String acao = obterTexto(req.getParameter("acao"), "salvar");
        if ("excluir".equalsIgnoreCase(acao)) {
            excluirPet(req, resp, usuario);
            return;
        }

        salvarOuAtualizarPet(req, resp, usuario);
    }

    private void exibirDetalhes(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        int idPet = parseIntSeguro(req.getParameter("id"), 0);
        if (idPet <= 0) {
            resp.sendRedirect(req.getContextPath() + "/index.jsp");
            return;
        }

        try {
            Pet pet = petDAO.buscarPorId(idPet);
            if (pet == null) {
                resp.sendRedirect(req.getContextPath() + "/index.jsp");
                return;
            }
            req.setAttribute("pet", pet);
            req.getRequestDispatcher("/detalhes-pet.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Erro ao carregar detalhes do pet.", e);
        }
    }

    private void exibirFormularioCadastro(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        Usuario usuario = obterAnuncianteLogado(req, resp);
        if (usuario == null) {
            return;
        }

        int idPet = parseIntSeguro(req.getParameter("id"), 0);
        if (idPet > 0) {
            try {
                Pet pet = petDAO.buscarPorId(idPet);
                if (pet != null && pet.getIdAnunciante() == usuario.getId()) {
                    req.setAttribute("pet", pet);
                }
            } catch (SQLException e) {
                req.setAttribute("erro", "Não foi possível carregar o pet para edição: " + e.getMessage());
            }
        }

        req.getRequestDispatcher("/cadastro-pet.jsp").forward(req, resp);
    }

    private void listarPets(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {

        try {
            List<Pet> pets = petDAO.listarDisponiveis();
            req.setAttribute("pets", pets);
            req.getRequestDispatcher("/index.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException("Erro ao listar pets disponíveis.", e);
        }
    }

    private void salvarOuAtualizarPet(HttpServletRequest req, HttpServletResponse resp, Usuario usuario)
        throws ServletException, IOException {

        int idPet = parseIntSeguro(req.getParameter("idPet"), 0);
        Pet pet = montarPetDaRequisicao(req, usuario.getId());
        pet.setIdPet(idPet);

        if (pet.getNome().isEmpty() || pet.getEspecie().isEmpty()
            || pet.getPorte().isEmpty() || pet.getSexo().isEmpty() || pet.getCidade().isEmpty()) {
            req.setAttribute("erro", "Preencha todos os campos obrigatórios do animal.");
            req.setAttribute("pet", pet);
            req.getRequestDispatcher("/cadastro-pet.jsp").forward(req, resp);
            return;
        }

        try {
            String fotoEnviada = UploadUtil.salvarFotoPet(req.getPart("foto"), getServletContext());
            if (fotoEnviada != null) {
                pet.setFotoUrl(fotoEnviada);
            } else if (pet.getFotoUrl().isEmpty() && idPet > 0) {
                Pet existente = petDAO.buscarPorId(idPet);
                if (existente != null && existente.getIdAnunciante() == usuario.getId()) {
                    pet.setFotoUrl(existente.getFotoUrl());
                }
            }

            if (idPet > 0) {
                petDAO.atualizar(pet);
            } else {
                petDAO.cadastrar(pet);
            }

            resp.sendRedirect(req.getContextPath() + "/detalhes-pet?id=" + pet.getIdPet() + "&msg=salvo");
        } catch (IllegalArgumentException e) {
            req.setAttribute("erro", e.getMessage());
            req.setAttribute("pet", pet);
            req.getRequestDispatcher("/cadastro-pet.jsp").forward(req, resp);
        } catch (SQLException e) {
            req.setAttribute("erro", "Erro ao salvar pet no banco de dados: " + e.getMessage());
            req.setAttribute("pet", pet);
            req.getRequestDispatcher("/cadastro-pet.jsp").forward(req, resp);
        }
    }

    private void excluirPet(HttpServletRequest req, HttpServletResponse resp, Usuario usuario)
        throws IOException, ServletException {

        int idPet = parseIntSeguro(req.getParameter("idPet"), 0);
        try {
            if (idPet > 0) {
                petDAO.excluir(idPet, usuario.getId());
            }
            resp.sendRedirect(req.getContextPath() + "/index.jsp?msg=pet_excluido");
        } catch (SQLException e) {
            throw new ServletException("Erro ao excluir pet.", e);
        }
    }

    private Pet montarPetDaRequisicao(HttpServletRequest req, int idAnunciante) {
        Pet pet = new Pet();
        pet.setIdAnunciante(idAnunciante);
        pet.setNome(obterTexto(req.getParameter("nome"), ""));
        pet.setEspecie(obterTexto(req.getParameter("especie"), ""));
        pet.setPorte(obterTexto(req.getParameter("porte"), ""));
        pet.setSexo(obterTexto(req.getParameter("sexo"), ""));
        pet.setIdade(obterTexto(req.getParameter("idade"), ""));
        pet.setTemperamento(obterTexto(req.getParameter("temperamento"), ""));
        pet.setCidade(obterTexto(req.getParameter("cidade"), ""));
        pet.setFotoUrl(obterTexto(req.getParameter("fotoUrl"), ""));
        pet.setHistoriaResgate(obterTexto(req.getParameter("historiaResgate"), ""));
        pet.setVacinado(req.getParameter("vacinado") != null);
        pet.setCastrado(req.getParameter("castrado") != null);
        pet.setVermifugado(req.getParameter("vermifugado") != null);
        pet.setNecessidadesEspeciais(obterTexto(req.getParameter("necessidadesEspeciais"), ""));
        pet.setStatus(obterTexto(req.getParameter("status"), "Disponível"));

        pet.setEscalaPorte(parseEscala(req.getParameter("escalaPorte"), 3));
        pet.setNivelEnergia(parseEscala(req.getParameter("nivelEnergia"), 3));
        pet.setSociabilidade(parseEscala(req.getParameter("sociabilidade"), 3));
        pet.setIndependencia(parseEscala(req.getParameter("independencia"), 3));
        pet.setCustoManutencao(parseEscala(req.getParameter("custoManutencao"), 3));
        pet.setIndiceSaude(pet.calcularIndiceSaudeAutomatico());
        return pet;
    }

    private Usuario obterAnuncianteLogado(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

        HttpSession session = req.getSession(false);
        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuarioLogado") : null;
        if (usuario == null || !usuario.isAnunciante()) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return null;
        }
        return usuario;
    }

    private int parseEscala(String valor, int padrao) {
        int parsed = parseIntSeguro(valor, padrao);
        return Math.max(1, Math.min(5, parsed));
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
