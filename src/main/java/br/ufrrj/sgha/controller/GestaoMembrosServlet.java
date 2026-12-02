package br.ufrrj.sgha.controller;

import br.ufrrj.sgha.dao.MembroComissaoDAO;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.MembroComissao;
import br.ufrrj.sgha.model.PerfilComissao;
import jakarta.persistence.PersistenceException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/coordenacao/membros")
public class GestaoMembrosServlet extends HttpServlet {
    private final MembroComissaoDAO membroDAO = new MembroComissaoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        if (!exigirCoordenador(req, res)) {
            return;
        }
        prepararTela(req);
        req.getRequestDispatcher("/WEB-INF/views/gestao-membros.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!exigirCoordenador(req, res)) {
            return;
        }

        try {
            String acao = req.getParameter("acao");
            if ("cadastrar".equals(acao)) {
                cadastrar(req);
            } else if ("adicionar-atuacao".equals(acao)) {
                adicionarAtuacao(req);
            } else if ("encerrar-atuacao".equals(acao)) {
                membroDAO.encerrarAtuacao(lerId(req, "atuacaoId"), lerData(req, "dataFim"));
            } else if ("inativar-atuacao".equals(acao)) {
                membroDAO.inativarAtuacao(lerId(req, "atuacaoId"));
            } else {
                throw new IllegalArgumentException("Ação não reconhecida.");
            }
            res.sendRedirect(req.getContextPath() + "/coordenacao/membros?salvo=1");
        } catch (IllegalArgumentException | IllegalStateException e) {
            req.setAttribute("erro", e.getMessage());
            prepararTela(req);
            req.getRequestDispatcher("/WEB-INF/views/gestao-membros.jsp").forward(req, res);
        } catch (PersistenceException e) {
            req.setAttribute("erro", "Não foi possível salvar os dados. Confira se o usuário já existe.");
            prepararTela(req);
            req.getRequestDispatcher("/WEB-INF/views/gestao-membros.jsp").forward(req, res);
        }
    }

    private void cadastrar(HttpServletRequest req) {
        MembroComissao membro = new MembroComissao(
                req.getParameter("username"),
                req.getParameter("senha"),
                req.getParameter("nomeCompleto"));
        membro.setEmail(req.getParameter("email"));
        membro.setDepartamento(req.getParameter("departamento"));
        membro.setFormacao(req.getParameter("formacao"));

        AtuacaoComissao primeiraAtuacao = new AtuacaoComissao(
                lerPerfil(req), lerData(req, "dataInicio"), lerDataOpcional(req, "dataValidade"));
        membroDAO.cadastrarMembro(membro, primeiraAtuacao);
    }

    private void adicionarAtuacao(HttpServletRequest req) {
        AtuacaoComissao atuacao = new AtuacaoComissao(
                lerPerfil(req), lerData(req, "dataInicio"), lerDataOpcional(req, "dataValidade"));
        membroDAO.adicionarAtuacao(lerId(req, "membroId"), atuacao);
    }

    private boolean exigirCoordenador(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession sessao = req.getSession(false);
        Object id = sessao == null ? null : sessao.getAttribute("atuacaoId");
        if (!(id instanceof Long)) {
            res.sendRedirect(req.getContextPath() + "/comissao/login");
            return false;
        }

        AtuacaoComissao atuacao = membroDAO.buscarAtuacaoPorId((Long) id);
        if (atuacao == null || atuacao.getMembro() == null || !atuacao.getMembro().isAtivo()
                || !atuacao.isVigenteEm(LocalDate.now())) {
            if (atuacao != null && atuacao.getMembro() != null && atuacao.getMembro().isAtivo()) {
                membroDAO.inativarContaSeSemAtuacaoVigenteOuFutura(atuacao.getMembro().getId());
            }
            sessao.invalidate();
            res.sendRedirect(req.getContextPath() + "/comissao/login");
            return false;
        }
        if (atuacao.getPerfil() != PerfilComissao.COORDENADOR) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return false;
        }
        req.setAttribute("atuacao", atuacao);
        return true;
    }

    private void prepararTela(HttpServletRequest req) {
        List<MembroComissao> membros = membroDAO.listarMembros();
        req.setAttribute("membros", membros);
        req.setAttribute("perfis", PerfilComissao.values());
        req.setAttribute("hoje", LocalDate.now().toString());
    }

    private PerfilComissao lerPerfil(HttpServletRequest req) {
        try {
            return PerfilComissao.valueOf(req.getParameter("perfil"));
        } catch (IllegalArgumentException | NullPointerException e) {
            throw new IllegalArgumentException("Selecione um perfil válido.");
        }
    }

    private Long lerId(HttpServletRequest req, String nome) {
        try {
            long id = Long.parseLong(req.getParameter(nome));
            if (id <= 0) {
                throw new NumberFormatException();
            }
            return id;
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Identificador inválido.");
        }
    }

    private LocalDate lerData(HttpServletRequest req, String nome) {
        LocalDate data = lerDataOpcional(req, nome);
        if (data == null) {
            throw new IllegalArgumentException("Informe a data de início ou encerramento.");
        }
        return data;
    }

    private LocalDate lerDataOpcional(HttpServletRequest req, String nome) {
        String valor = req.getParameter(nome);
        if (valor == null || valor.isBlank()) {
            return null;
        }
        try {
            return LocalDate.parse(valor);
        } catch (RuntimeException e) {
            throw new IllegalArgumentException("Informe uma data válida.");
        }
    }
}
