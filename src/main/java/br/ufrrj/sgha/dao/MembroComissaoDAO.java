package br.ufrrj.sgha.dao;

import br.ufrrj.sgha.config.JPAUtil;
import br.ufrrj.sgha.model.AtuacaoComissao;
import br.ufrrj.sgha.model.MembroComissao;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import jakarta.persistence.NoResultException;
import java.time.LocalDate;
import java.util.List;
import java.util.Locale;

public class MembroComissaoDAO {

    public MembroComissaoDAO() {
    }

    public AtuacaoComissao autenticarComissao(String username, String senha) {
        if (username == null || username.isBlank() || senha == null || senha.isBlank()) {
            throw new IllegalArgumentException("Informe usuário e senha.");
        }

        EntityManager em = JPAUtil.criarEntityManager();
        try {
            MembroComissao membro = em.createQuery(
                    "SELECT DISTINCT m FROM MembroComissao m "
                    + "LEFT JOIN FETCH m.atuacoes "
                    + "WHERE m.username = :user",
                    MembroComissao.class)
                    .setParameter("user", username.trim())
                    .getSingleResult();

            if (!membro.getSenha().equals(senha)) {
                throw new IllegalArgumentException("Usuário ou senha inválidos.");
            }

            AtuacaoComissao vigente = membro.getAtuacaoVigente();
            if (vigente == null) {
                if (membro.isAtivo() && !membro.temAtuacaoVigenteOuFutura(LocalDate.now())) {
                    inativarContaSeSemAtuacaoVigenteOuFutura(membro.getId());
                }
                throw new IllegalStateException("Conta inativa ou sem mandato vigente no sistema.");
            }
            return vigente;
        } catch (NoResultException e) {
            throw new IllegalArgumentException("Usuário ou senha inválidos.");
        } finally {
            em.close();
        }
    }

    public AtuacaoComissao buscarAtuacaoPorId(Long id) {
        if (id == null) {
            return null;
        }
        EntityManager em = JPAUtil.criarEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM AtuacaoComissao a JOIN FETCH a.membro WHERE a.id = :id",
                    AtuacaoComissao.class)
                    .setParameter("id", id)
                    .getSingleResult();
        } catch (NoResultException e) {
            return null;
        } finally {
            em.close();
        }
    }

    public List<MembroComissao> listarMembros() {
        return executarEmTransacao(em -> {
            List<Long> ids = em.createQuery(
                    "SELECT m.id FROM MembroComissao m ORDER BY m.nomeCompleto",
                    Long.class)
                    .getResultList();
            for (Long id : ids) {
                MembroComissao membro = em.find(MembroComissao.class, id, LockModeType.PESSIMISTIC_WRITE);
                if (membro != null) {
                    membro.getAtuacoes().size();
                    membro.desativarSeSemAtuacaoVigenteOuFutura(LocalDate.now());
                }
            }
            return em.createQuery(
                    "SELECT DISTINCT m FROM MembroComissao m "
                    + "LEFT JOIN FETCH m.atuacoes ORDER BY m.nomeCompleto",
                    MembroComissao.class)
                    .getResultList();
        });
    }

    public void cadastrarMembro(MembroComissao membro, AtuacaoComissao primeiraAtuacao) {
        if (membro == null || primeiraAtuacao == null) {
            throw new IllegalArgumentException("Informe os dados do membro e sua primeira atuação.");
        }

        executarEmTransacao(em -> {
            Long existente = em.createQuery(
                    "SELECT COUNT(m) FROM MembroComissao m WHERE LOWER(m.username) = :username",
                    Long.class)
                    .setParameter("username", membro.getUsername().toLowerCase(Locale.ROOT))
                    .getSingleResult();
            if (existente > 0) {
                throw new IllegalStateException("Já existe uma conta com esse usuário.");
            }
            membro.adicionarAtuacao(primeiraAtuacao);
            em.persist(membro);
            return null;
        });
    }

    public void adicionarAtuacao(Long membroId, AtuacaoComissao novaAtuacao) {
        if (membroId == null || novaAtuacao == null) {
            throw new IllegalArgumentException("Informe o membro e os dados da nova atuação.");
        }

        executarEmTransacao(em -> {
            MembroComissao membro = buscarMembroGerenciado(em, membroId);
            if (membro == null) {
                throw new IllegalArgumentException("Membro não encontrado.");
            }
            membro.adicionarAtuacao(novaAtuacao);
            membro.setAtivo(true);
            em.persist(novaAtuacao);
            return null;
        });
    }

    public void encerrarAtuacao(Long atuacaoId, LocalDate dataFim) {
        if (atuacaoId == null || dataFim == null) {
            throw new IllegalArgumentException("Informe a atuação e a data de encerramento.");
        }

        executarEmTransacao(em -> {
            AtuacaoComissao atuacao = buscarAtuacaoGerenciada(em, atuacaoId);
            if (atuacao == null) {
                throw new IllegalArgumentException("Atuação não encontrada.");
            }
            if (!atuacao.isAtiva()) {
                throw new IllegalStateException("Esta atuação já foi encerrada ou inativada.");
            }
            if (dataFim.isBefore(atuacao.getDataInicio())) {
                throw new IllegalArgumentException("A data de encerramento não pode anteceder o início da atuação.");
            }
            atuacao.setDataValidade(dataFim);
            if (!dataFim.isAfter(LocalDate.now())) {
                atuacao.setAtiva(false);
            }
            atuacao.getMembro().desativarSeSemAtuacaoVigenteOuFutura(LocalDate.now());
            return null;
        });
    }

    public void inativarAtuacao(Long atuacaoId) {
        if (atuacaoId == null) {
            throw new IllegalArgumentException("Informe a atuação a inativar.");
        }

        executarEmTransacao(em -> {
            AtuacaoComissao atuacao = buscarAtuacaoGerenciada(em, atuacaoId);
            if (atuacao == null) {
                throw new IllegalArgumentException("Atuação não encontrada.");
            }
            atuacao.setAtiva(false);
            atuacao.getMembro().desativarSeSemAtuacaoVigenteOuFutura(LocalDate.now());
            return null;
        });
    }

    private MembroComissao buscarMembroGerenciado(EntityManager em, Long id) {
        MembroComissao membro = em.find(MembroComissao.class, id, LockModeType.PESSIMISTIC_WRITE);
        if (membro != null) {
            membro.getAtuacoes().size();
        }
        return membro;
    }

    public void inativarContaSeSemAtuacaoVigenteOuFutura(Long membroId) {
        if (membroId == null) {
            throw new IllegalArgumentException("Informe o membro a inativar.");
        }
        executarEmTransacao(em -> {
            MembroComissao membro = buscarMembroGerenciado(em, membroId);
            if (membro != null) {
                membro.desativarSeSemAtuacaoVigenteOuFutura(LocalDate.now());
            }
            return null;
        });
    }

    private AtuacaoComissao buscarAtuacaoGerenciada(EntityManager em, Long id) {
        List<Long> membros = em.createQuery(
                "SELECT a.membro.id FROM AtuacaoComissao a WHERE a.id = :id", Long.class)
                .setParameter("id", id)
                .getResultList();
        if (membros.isEmpty()) {
            return null;
        }
        MembroComissao membro = buscarMembroGerenciado(em, membros.get(0));
        if (membro == null) {
            return null;
        }
        for (AtuacaoComissao atuacao : membro.getAtuacoes()) {
            if (id.equals(atuacao.getId())) {
                return atuacao;
            }
        }
        return null;
    }

    private <T> T executarEmTransacao(java.util.function.Function<EntityManager, T> operacao) {
        EntityManager em = JPAUtil.criarEntityManager();
        EntityTransaction transacao = em.getTransaction();
        try {
            transacao.begin();
            T resultado = operacao.apply(em);
            transacao.commit();
            return resultado;
        } catch (RuntimeException e) {
            if (transacao.isActive()) {
                transacao.rollback();
            }
            throw e;
        } finally {
            em.close();
        }
    }
}
