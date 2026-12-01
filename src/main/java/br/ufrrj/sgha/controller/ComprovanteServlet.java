package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.MembroComissaoDAO;
import br.ufrrj.sgha.dao.SolicitacaoDAO;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.ArmazenamentoComprovantes;
import br.ufrrj.sgha.model.PerfilComissao;
import br.ufrrj.sgha.model.Solicitacao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.util.Locale;

@WebServlet("/comprovante")
public class ComprovanteServlet extends HttpServlet {
    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();
    private final MembroComissaoDAO membroDAO = new MembroComissaoDAO();
    private final ArmazenamentoComprovantes armazenamento = new ArmazenamentoComprovantes();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        Long id = lerId(req.getParameter("id"));
        if (id == null) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Solicitacao solicitacao = solicitacaoDAO.buscarSolicitacaoPorId(id);
        if (solicitacao == null || solicitacao.getCaminhoArquivoComprovante() == null
                || solicitacao.getCaminhoArquivoComprovante().isBlank()) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        if (!temPermissao(req, solicitacao)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            enviarArquivo(res, solicitacao.getCaminhoArquivoComprovante());
        } catch (InvalidPathException | SecurityException e) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void enviarArquivo(HttpServletResponse res, String caminhoBanco) throws IOException {
        Path diretorio = armazenamento.getDiretorio().toAbsolutePath().normalize();
        Path arquivo = Paths.get(caminhoBanco).toAbsolutePath().normalize();
        if (!arquivo.startsWith(diretorio) || !Files.isRegularFile(arquivo) || !Files.isReadable(arquivo)) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Path diretorioReal = diretorio.toRealPath();
        Path arquivoReal = arquivo.toRealPath();
        if (!arquivoReal.startsWith(diretorioReal)) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String tipo = tipoConteudo(arquivoReal.getFileName().toString());
        if (tipo == null) {
            res.sendError(HttpServletResponse.SC_UNSUPPORTED_MEDIA_TYPE);
            return;
        }

        res.setContentType(tipo);
        res.setHeader("Content-Disposition", "inline; filename=\"comprovante" + extensao(arquivoReal) + "\"");
        res.setHeader("X-Content-Type-Options", "nosniff");
        res.setHeader("Cache-Control", "private, no-store");
        res.setContentLengthLong(Files.size(arquivoReal));
        Files.copy(arquivoReal, res.getOutputStream());
    }

    private boolean temPermissao(HttpServletRequest req, Solicitacao solicitacao) {
        HttpSession sessao = req.getSession(false);
        if (sessao == null) {
            return false;
        }

        Object discenteId = sessao.getAttribute("discenteId");
        if (discenteId instanceof Long) {
            return solicitacao.getDiscente() != null
                    && discenteId.equals(solicitacao.getDiscente().getId());
        }

        Object atuacaoId = sessao.getAttribute("atuacaoId");
        if (!(atuacaoId instanceof Long)) {
            return false;
        }
        AtuacaoComissao atuacao = membroDAO.buscarAtuacaoPorId((Long) atuacaoId);
        if (atuacao == null || atuacao.getMembro() == null || !atuacao.getMembro().isAtivo()
                || !atuacao.isVigenteEm(LocalDate.now())) {
            if (atuacao != null && atuacao.getMembro() != null && atuacao.getMembro().isAtivo()) {
                membroDAO.inativarContaSeSemAtuacaoVigenteOuFutura(atuacao.getMembro().getId());
            }
            sessao.invalidate();
            return false;
        }

        PerfilComissao perfil = atuacao.getPerfil();
        return perfil == PerfilComissao.COORDENADOR
                || perfil == PerfilComissao.SECRETARIO
                || perfil.podeAnalisar(solicitacao.getTipoHoras());
    }

    private Long lerId(String valor) {
        try {
            long id = Long.parseLong(valor);
            return id > 0 ? id : null;
        } catch (NumberFormatException | NullPointerException e) {
            return null;
        }
    }

    private String tipoConteudo(String nome) {
        String nomeNormalizado = nome.toLowerCase(Locale.ROOT);
        if (nomeNormalizado.endsWith(".pdf")) {
            return "application/pdf";
        }
        if (nomeNormalizado.endsWith(".png")) {
            return "image/png";
        }
        if (nomeNormalizado.endsWith(".jpg") || nomeNormalizado.endsWith(".jpeg")) {
            return "image/jpeg";
        }
        return null;
    }

    private String extensao(Path arquivo) {
        String nome = arquivo.getFileName().toString();
        int ponto = nome.lastIndexOf('.');
        return ponto < 0 ? "" : nome.substring(ponto).toLowerCase(Locale.ROOT);
    }
}
