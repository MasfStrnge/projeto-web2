package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.DiscenteDAO;
import br.ufrrj.sgha.dao.MembroComissaoDAO;
import br.ufrrj.sgha.dao.SolicitacaoDAO;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.Discente;
import br.ufrrj.sgha.model.PerfilComissao;
import br.ufrrj.sgha.model.Solicitacao;
import br.ufrrj.sgha.model.StatusSolicitacao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@WebServlet("/comissao/painel")
public class PainelComissaoServlet extends HttpServlet {
    private static final int TEMPO_INATIVIDADE_SEGUNDOS = 120;

    private final MembroComissaoDAO membroComissaoDAO = new MembroComissaoDAO();
    private final DiscenteDAO discenteDAO = new DiscenteDAO();
    private final SolicitacaoDAO solicitacaoDAO = new SolicitacaoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        AtuacaoComissao atuacao = obterAtuacaoSessao(req, res);
        if (atuacao == null) {
            return;
        }

        prepararPainel(req, atuacao);
        req.getRequestDispatcher("/WEB-INF/views/dashboard-comissao.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        AtuacaoComissao atuacao = obterAtuacaoSessao(req, res);
        if (atuacao == null) {
            return;
        }

        try {
            long id = Long.parseLong(req.getParameter("idSolicitacao"));
            String acao = req.getParameter("acao");
            Solicitacao solicitacao = solicitacaoDAO.buscarSolicitacaoPorId(id);
            if (solicitacao == null) {
                throw new IllegalArgumentException("Solicitação não encontrada.");
            }

            if ("parecer".equals(acao)) {
                solicitacao.registrarParecer(
                        Integer.parseInt(req.getParameter("horasConcedidas")),
                        req.getParameter("parecerPublico"),
                        req.getParameter("observacaoAdministrativa"),
                        atuacao);
            } else if ("parecer-colegiado".equals(acao)) {
                solicitacao.registrarParecerColegiado(
                        Integer.parseInt(req.getParameter("horasConcedidas")),
                        req.getParameter("parecerPublico"),
                        req.getParameter("observacaoAdministrativa"),
                        atuacao);
            } else if ("corrigir-nome".equals(acao)) {
                solicitacao.corrigirNomeDocumento(req.getParameter("nomeDocumento"), atuacao);
            } else if ("cancelar-admin".equals(acao)) {
                solicitacao.cancelarAdministrativamente(req.getParameter("motivo"), atuacao);
            } else if ("restaurar".equals(acao)) {
                solicitacao.restaurar(req.getParameter("motivo"), atuacao);
            } else {
                throw new IllegalArgumentException("Ação não reconhecida.");
            }
            solicitacaoDAO.atualizar(solicitacao);
            res.sendRedirect(req.getContextPath() + "/comissao/painel");
        } catch (NumberFormatException e) {
            req.setAttribute("erro", "Informe um identificador e uma quantidade de horas válidos.");
            prepararPainel(req, atuacao);
            req.getRequestDispatcher("/WEB-INF/views/dashboard-comissao.jsp").forward(req, res);
        } catch (IllegalArgumentException | IllegalStateException e) {
            req.setAttribute("erro", e.getMessage());
            prepararPainel(req, atuacao);
            req.getRequestDispatcher("/WEB-INF/views/dashboard-comissao.jsp").forward(req, res);
        }
    }

    private void prepararPainel(HttpServletRequest req, AtuacaoComissao atuacao) {
        String busca = req.getParameter("busca");
        List<Solicitacao> solicitacoes = listarVisiveis(atuacao.getPerfil(), busca);
        Map<Long, List<Solicitacao>> duplicidades = solicitacoes.stream()
                .filter(s -> s.getId() != null)
                .collect(Collectors.toMap(Solicitacao::getId,
                        solicitacaoDAO::buscarPossiveisDuplicidades,
                        (primeira, segunda) -> primeira));

        req.setAttribute("atuacao", atuacao);
        req.setAttribute("solicitacoes", solicitacoes);
        req.setAttribute("duplicidadesPorId", duplicidades);
        req.setAttribute("busca", busca == null ? "" : busca.trim());
    }

    private List<Solicitacao> listarVisiveis(PerfilComissao perfil, String termoBusca) {
        if (perfil == PerfilComissao.SECRETARIO) {
            List<Solicitacao> consulta = solicitacaoDAO.listarParaConsulta();
            if (termoBusca == null || termoBusca.isBlank()) {
                return consulta;
            }
            Set<Long> discentesEncontrados = discenteDAO.buscarPorNomeOuMatricula(termoBusca).stream()
                    .map(Discente::getId)
                    .collect(Collectors.toSet());
            return consulta.stream()
                    .filter(s -> discentesEncontrados.contains(s.getDiscente().getId()))
                    .collect(Collectors.toList());
        }

        if (perfil == PerfilComissao.COORDENADOR) {
            return solicitacaoDAO.listarParaConsulta();
        }

        return solicitacaoDAO.listarTodasSolicitacoes().stream()
                .filter(s -> s.getTipoHoras() != null && perfil.podeAnalisar(s.getTipoHoras()))
                .filter(s -> s.getStatus() != StatusSolicitacao.CRIADA
                        && s.getStatus() != StatusSolicitacao.CANCELADA)
                .collect(Collectors.toList());
    }

    private AtuacaoComissao obterAtuacaoSessao(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession sessao = req.getSession(false);
        Object id = sessao == null ? null : sessao.getAttribute("atuacaoId");
        if (!(id instanceof Long)) {
            res.sendRedirect(req.getContextPath() + "/comissao/login");
            return null;
        }

        AtuacaoComissao atuacao = membroComissaoDAO.buscarAtuacaoPorId((Long) id);
        if (atuacao == null || atuacao.getMembro() == null
                || !atuacao.getMembro().isAtivo()
                || !atuacao.isVigenteEm(LocalDate.now())) {
            sessao.invalidate();
            res.sendRedirect(req.getContextPath() + "/comissao/login");
            return null;
        }
        sessao.setMaxInactiveInterval(TEMPO_INATIVIDADE_SEGUNDOS);
        return atuacao;
    }
}
