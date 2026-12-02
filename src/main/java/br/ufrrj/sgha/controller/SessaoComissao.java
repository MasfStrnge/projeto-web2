package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.MembroComissaoDAO;
import br.ufrrj.sgha.model.AtuacaoComissao;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;

final class SessaoComissao {
    static final String ATRIBUTO_ATUACAO_ID = "atuacaoId";

    private static final String ATRIBUTO_SUCESSO = "mensagemSucessoPendente";
    private static final String ATRIBUTO_ERRO = "mensagemErroPendente";
    private static final MembroComissaoDAO MEMBRO_DAO = new MembroComissaoDAO();

    private SessaoComissao() {
    }

    static AtuacaoComissao exigirAtuacao(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession sessao = req.getSession(false);
        Object id = sessao == null ? null : sessao.getAttribute(ATRIBUTO_ATUACAO_ID);
        if (!(id instanceof Long)) {
            res.sendRedirect(req.getContextPath() + "/comissao/login");
            return null;
        }

        AtuacaoComissao atuacao = MEMBRO_DAO.buscarAtuacaoPorId((Long) id);
        if (atuacao == null || atuacao.getMembro() == null
                || !atuacao.getMembro().isAtivo()
                || !atuacao.isVigenteEm(LocalDate.now())) {
            if (atuacao != null && atuacao.getMembro() != null && atuacao.getMembro().isAtivo()) {
                MEMBRO_DAO.inativarContaSeSemAtuacaoVigenteOuFutura(atuacao.getMembro().getId());
            }
            sessao.invalidate();
            res.sendRedirect(req.getContextPath() + "/comissao/login");
            return null;
        }
        req.setAttribute("atuacao", atuacao);
        return atuacao;
    }

    static void guardarSucesso(HttpServletRequest req, String mensagem) {
        req.getSession().setAttribute(ATRIBUTO_SUCESSO, mensagem);
    }

    static void guardarErro(HttpServletRequest req, String mensagem) {
        req.getSession().setAttribute(ATRIBUTO_ERRO, mensagem);
    }

    //Move as mensagens guardadas antes de um redirect para a requisição atual (uma só vez).
    static void transferirMensagens(HttpServletRequest req) {
        HttpSession sessao = req.getSession(false);
        if (sessao == null) {
            return;
        }
        Object sucesso = sessao.getAttribute(ATRIBUTO_SUCESSO);
        if (sucesso != null) {
            req.setAttribute("sucesso", sucesso);
            sessao.removeAttribute(ATRIBUTO_SUCESSO);
        }
        Object erro = sessao.getAttribute(ATRIBUTO_ERRO);
        if (erro != null) {
            req.setAttribute("erro", erro);
            sessao.removeAttribute(ATRIBUTO_ERRO);
        }
    }
}