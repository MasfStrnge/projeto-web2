package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.SolicitacaoDAO;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.PerfilComissao;
import br.ufrrj.sgha.model.Solicitacao;
import br.ufrrj.sgha.model.StatusSolicitacao;
import jakarta.persistence.PersistenceException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.format.DateTimeFormatter;

@WebServlet("/comissao/analise")
public class AnaliseSolicitacaoServlet extends HttpServlet {
    private static final String VIEW = "/WEB-INF/views/analise-solicitacao.jsp";
    private static final DateTimeFormatter FORMATO_DATA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        AtuacaoComissao atuacao = SessaoComissao.exigirAtuacao(req, res);
        if (atuacao == null) {
            return;
        }
        Solicitacao solicitacao = buscarVisivel(lerId(req.getParameter("id")), atuacao);
        if (solicitacao == null) {
            voltarAoPainelComErro(req, res);
            return;
        }
        exibir(req, res, atuacao, solicitacao);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        AtuacaoComissao atuacao = SessaoComissao.exigirAtuacao(req, res);
        if (atuacao == null) {
            return;
        }
        Long id = lerId(req.getParameter("id"));
        Solicitacao solicitacao = buscarVisivel(id, atuacao);
        if (solicitacao == null) {
            voltarAoPainelComErro(req, res);
            return;
        }

        String acao = req.getParameter("acao");
        try {
            String mensagem = aplicarAcao(acao, solicitacao, atuacao, req);
            solicitacaoDAO.atualizar(solicitacao);
            SessaoComissao.guardarSucesso(req, mensagem);
            res.sendRedirect(req.getContextPath() + destinoApos(acao, id));
        } catch (IllegalArgumentException | IllegalStateException e) {
            // Inclui regra de negócio violada e conflito de versão (outra pessoa alterou antes).
            reexibirComErro(req, res, atuacao, id, e.getMessage());
        } catch (PersistenceException e) {
            getServletContext().log("Falha ao gravar a solicitação " + id, e);
            reexibirComErro(req, res, atuacao, id,
                    "Não foi possível gravar no banco de dados. Tente novamente em instantes.");
        }
    }

    private String aplicarAcao(String acao, Solicitacao solicitacao, AtuacaoComissao atuacao,
                               HttpServletRequest req) {
        if ("parecer".equals(acao)) {
            solicitacao.registrarParecer(lerHoras(req), req.getParameter("parecerPublico"),
                    req.getParameter("observacaoAdministrativa"), atuacao);
            return "Parecer registrado.";
        }
        if ("parecerColegiado".equals(acao)) {
            solicitacao.registrarParecerColegiado(lerHoras(req), req.getParameter("parecerPublico"),
                    req.getParameter("observacaoAdministrativa"), atuacao);
            return "Parecer do Colegiado registrado. A solicitação foi concluída.";
        }
        if ("corrigirNome".equals(acao)) {
            solicitacao.corrigirNomeDocumento(req.getParameter("novoNome"), atuacao);
            return "Nome do documento corrigido.";
        }
        if ("cancelar".equals(acao)) {
            solicitacao.cancelarAdministrativamente(req.getParameter("motivo"), atuacao);
            return "Solicitação cancelada administrativamente.";
        }
        if ("restaurar".equals(acao)) {
            solicitacao.restaurar(req.getParameter("motivo"), atuacao);
            return "Solicitação restaurada ao status anterior.";
        }
        throw new IllegalArgumentException("Ação desconhecida.");
    }

    private String destinoApos(String acao, Long id) {
        if ("corrigirNome".equals(acao)) {
            return "/comissao/analise?id=" + id;
        }
        if ("restaurar".equals(acao)) {
            return "/comissao/painel?aba=canceladas";
        }
        return "/comissao/painel";
    }

    private void exibir(HttpServletRequest req, HttpServletResponse res, AtuacaoComissao atuacao,
                        Solicitacao solicitacao) throws ServletException, IOException {
        PerfilComissao perfil = atuacao.getPerfil();
        StatusSolicitacao status = solicitacao.getStatus();
        boolean perfilAnalisaEsteTipo = perfil.podeAnalisar(solicitacao.getTipoHoras());

        req.setAttribute("solicitacao", solicitacao);
        req.setAttribute("formatoData", FORMATO_DATA);
        req.setAttribute("emRecurso", status == StatusSolicitacao.RECURSO);
        req.setAttribute("podeEmitirParecer", perfilAnalisaEsteTipo
                && (status == StatusSolicitacao.ENVIADA || status == StatusSolicitacao.RECURSO));
        req.setAttribute("podeEmitirParecerColegiado",
                perfil.podeDecidirComoColegiado() && status == StatusSolicitacao.RECURSO_COLEGIADO);
        req.setAttribute("podeCorrigirNome", perfilAnalisaEsteTipo && solicitacao.isAguardandoParecer());
        req.setAttribute("podeCancelar",
                perfil.podeGerirCancelamentos() && status != StatusSolicitacao.CANCELADA);
        req.setAttribute("podeRestaurar",
                perfil.podeGerirCancelamentos() && solicitacao.isPermiteRestaurar());

        if (solicitacao.isAguardandoParecer()) {
            req.setAttribute("duplicidades", solicitacaoDAO.buscarPossiveisDuplicidades(solicitacao));
        }

        SessaoComissao.transferirMensagens(req);
        req.getRequestDispatcher(VIEW).forward(req, res);
    }

    private void reexibirComErro(HttpServletRequest req, HttpServletResponse res, AtuacaoComissao atuacao,
                                 Long id, String mensagem) throws ServletException, IOException {
        Solicitacao atualizada = buscarVisivel(id, atuacao);
        if (atualizada == null) {
            SessaoComissao.guardarErro(req, mensagem);
            res.sendRedirect(req.getContextPath() + "/comissao/painel");
            return;
        }
        req.setAttribute("erro", mensagem);
        exibir(req, res, atuacao, atualizada);
    }

    private void voltarAoPainelComErro(HttpServletRequest req, HttpServletResponse res) throws IOException {
        SessaoComissao.guardarErro(req, "Solicitação não encontrada ou indisponível para o seu perfil.");
        res.sendRedirect(req.getContextPath() + "/comissao/painel");
    }

    private Solicitacao buscarVisivel(Long id, AtuacaoComissao atuacao) {
        if (id == null) {
            return null;
        }
        Solicitacao solicitacao = solicitacaoDAO.buscarSolicitacaoPorId(id);
        return atuacao.getPerfil().podeVisualizar(solicitacao) ? solicitacao : null;
    }

    private int lerHoras(HttpServletRequest req) {
        String texto = req.getParameter("horasConcedidas");
        if (texto == null || texto.isBlank()) {
            throw new IllegalArgumentException("Informe as horas concedidas.");
        }
        try {
            return Integer.parseInt(texto.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Informe um valor numérico válido para as horas concedidas.");
        }
    }

    private Long lerId(String texto) {
        if (texto == null || texto.isBlank()) {
            return null;
        }
        try {
            return Long.valueOf(texto.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}