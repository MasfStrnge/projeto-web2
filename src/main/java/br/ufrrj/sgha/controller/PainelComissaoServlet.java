package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.DiscenteDAO;
import br.ufrrj.sgha.dao.SolicitacaoDAO;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.Discente;
import br.ufrrj.sgha.model.PerfilComissao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/comissao/painel")
public class PainelComissaoServlet extends HttpServlet {
    private static final String ABA_FILA = "fila";
    private static final String ABA_CONSULTA = "consulta";
    private static final String ABA_CANCELADAS = "canceladas";

    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();
    private final DiscenteDAO discenteDAO = new DiscenteDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        AtuacaoComissao atuacao = SessaoComissao.exigirAtuacao(req, res);
        if (atuacao == null) {
            return;
        }
        PerfilComissao perfil = atuacao.getPerfil();
        String aba = escolherAba(req.getParameter("aba"), perfil);

        req.setAttribute("aba", aba);
        req.setAttribute("abaFilaDisponivel", perfil.temFilaDeAnalise());
        req.setAttribute("abaConsultaDisponivel", perfil.podeConsultarGeral());
        req.setAttribute("abaCanceladasDisponivel", perfil.podeGerirCancelamentos());

        if (ABA_CONSULTA.equals(aba)) {
            carregarConsulta(req);
        } else if (ABA_CANCELADAS.equals(aba)) {
            req.setAttribute("solicitacoes", solicitacaoDAO.listarCanceladas());
        } else {
            req.setAttribute("solicitacoes", solicitacaoDAO.listarFilaDaComissao(perfil));
        }

        SessaoComissao.transferirMensagens(req);
        req.getRequestDispatcher("/WEB-INF/views/dashboard-comissao.jsp").forward(req, res);
    }

    //Só abre a aba pedida se o perfil tem direito a ela; senão cai na aba padrão do perfil.
    private String escolherAba(String pedida, PerfilComissao perfil) {
        if (ABA_CONSULTA.equals(pedida) && perfil.podeConsultarGeral()) {
            return ABA_CONSULTA;
        }
        if (ABA_CANCELADAS.equals(pedida) && perfil.podeGerirCancelamentos()) {
            return ABA_CANCELADAS;
        }
        if (ABA_FILA.equals(pedida) && perfil.temFilaDeAnalise()) {
            return ABA_FILA;
        }
        return perfil.temFilaDeAnalise() ? ABA_FILA : ABA_CONSULTA;
    }

    /**
     * Consulta geral. Com um discente escolhido, lista as solicitações dele; com um termo de
     * busca, lista os discentes encontrados; sem nenhum dos dois, lista todas as solicitações.
     */
    private void carregarConsulta(HttpServletRequest req) {
        Long idDiscente = lerId(req.getParameter("discenteId"));
        if (idDiscente != null) {
            Discente discente = discenteDAO.buscarPorId(idDiscente);
            if (discente != null) {
                req.setAttribute("discenteSelecionado", discente);
                req.setAttribute("solicitacoes", solicitacaoDAO.listarParaConsultaPorDiscenteId(idDiscente));
                return;
            }
        }

        String termo = req.getParameter("busca");
        if (termo != null && !termo.isBlank()) {
            req.setAttribute("termoBusca", termo.trim());
            req.setAttribute("discentes", discenteDAO.buscarPorNomeOuMatricula(termo));
            return;
        }
        req.setAttribute("solicitacoes", solicitacaoDAO.listarParaConsulta());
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