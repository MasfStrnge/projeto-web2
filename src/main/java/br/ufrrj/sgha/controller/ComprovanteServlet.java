package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.DiscenteDAO;
import br.ufrrj.sgha.dao.MembroComissaoDAO;
import br.ufrrj.sgha.dao.SolicitacaoDAO;
import br.ufrrj.sgha.model.ArmazenamentoComprovantes;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.Discente;
import br.ufrrj.sgha.model.Solicitacao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.util.Locale;

@WebServlet("/comprovante")
public class ComprovanteServlet extends HttpServlet {
    private final DiscenteDAO discenteDAO = new DiscenteDAO();
    private final MembroComissaoDAO membroComissaoDAO = new MembroComissaoDAO();
    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();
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
        if (solicitacao == null || solicitacao.getCaminhoArquivoComprovante() == null) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        if (!temPermissao(req, solicitacao)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Path arquivo = Paths.get(solicitacao.getCaminhoArquivoComprovante()).toAbsolutePath().normalize();
        Path diretorio = armazenamento.getDiretorio().toAbsolutePath().normalize();
        if (!arquivo.startsWith(diretorio) || !Files.isRegularFile(arquivo) || !Files.isReadable(arquivo)) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Path raizReal = diretorio.toRealPath();
        Path arquivoReal = arquivo.toRealPath();
        if (!arquivoReal.startsWith(raizReal)) {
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
            Discente discente = discenteDAO.buscarPorId((Long) discenteId);
            return discente != null && solicitacao.getDiscente() != null
                    && discente.getId().equals(solicitacao.getDiscente().getId());
        }

        Object atuacaoId = sessao.getAttribute("atuacaoId");
        if (!(atuacaoId instanceof Long)) {
            return false;
        }
        AtuacaoComissao atuacao = membroComissaoDAO.buscarAtuacaoPorId((Long) atuacaoId);
        if (atuacao == null || atuacao.getMembro() == null || !atuacao.getMembro().isAtivo()
                || !atuacao.isVigenteEm(LocalDate.now())) {
            sessao.invalidate();
            return false;
        }
        sessao.setMaxInactiveInterval(120);
        return atuacao.getPerfil() == br.ufrrj.sgha.model.PerfilComissao.COORDENADOR
                || atuacao.getPerfil() == br.ufrrj.sgha.model.PerfilComissao.SECRETARIO
                || atuacao.getPerfil().podeAnalisar(solicitacao.getTipoHoras());
    }

    private Long lerId(String valor) {
        try {
            return Long.valueOf(valor);
        } catch (NumberFormatException | NullPointerException e) {
            return null;
        }
    }

    private String tipoConteudo(String nome) {
        String normalizado = nome.toLowerCase(Locale.ROOT);
        if (normalizado.endsWith(".pdf")) {
            return "application/pdf";
        }
        if (normalizado.endsWith(".png")) {
            return "image/png";
        }
        if (normalizado.endsWith(".jpg") || normalizado.endsWith(".jpeg")) {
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
