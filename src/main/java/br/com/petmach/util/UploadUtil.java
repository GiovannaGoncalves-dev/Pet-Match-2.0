package br.com.petmach.util;

import jakarta.servlet.ServletContext;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Set;
import java.util.UUID;

/**
 * Utilitário para validar e salvar imagens enviadas via formulário multipart.
 */
public final class UploadUtil {

    private static final String DIRETORIO_RELATIVO = "assets/uploads/pets";
    private static final Set<String> EXTENSOES_PERMITIDAS = Set.of(".jpg", ".jpeg", ".png", ".webp", ".gif");

    private UploadUtil() {
    }

    /**
     * Salva a foto enviada no diretório público da aplicação web e retorna
     * o caminho relativo (ex.: "assets/uploads/pets/uuid.jpg"), ou null se nenhum arquivo foi enviado.
     */
    public static String salvarFotoPet(Part part, ServletContext context) throws IOException {
        if (part == null || part.getSize() <= 0) {
            return null;
        }

        String nomeOriginal = part.getSubmittedFileName();
        if (nomeOriginal == null || nomeOriginal.isBlank()) {
            return null;
        }

        String extensao = extrairExtensao(nomeOriginal);
        if (!EXTENSOES_PERMITIDAS.contains(extensao)) {
            throw new IllegalArgumentException(
                "Formato de imagem não suportado. Envie JPG, PNG, WEBP ou GIF."
            );
        }

        String raizWeb = context.getRealPath("/");
        if (raizWeb == null) {
            throw new IOException("Não foi possível resolver o diretório de upload no servidor.");
        }

        Path pastaDestino = Paths.get(raizWeb, DIRETORIO_RELATIVO);
        Files.createDirectories(pastaDestino);

        String nomeArquivo = UUID.randomUUID() + extensao;
        Path destino = pastaDestino.resolve(nomeArquivo);

        try (InputStream in = part.getInputStream()) {
            Files.copy(in, destino, StandardCopyOption.REPLACE_EXISTING);
        }

        return DIRETORIO_RELATIVO + "/" + nomeArquivo;
    }

    private static String extrairExtensao(String nomeArquivo) {
        String limpo = Paths.get(nomeArquivo).getFileName().toString().toLowerCase();
        int idx = limpo.lastIndexOf('.');
        return idx >= 0 ? limpo.substring(idx) : "";
    }
}
