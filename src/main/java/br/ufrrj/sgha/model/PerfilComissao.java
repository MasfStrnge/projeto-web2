package br.ufrrj.sgha.model;

public enum PerfilComissao {
    COMISSAO_EXTENSAO,
    COMISSAO_COMPLEMENTAR,
    COMISSAO_ESTAGIO,
    COORDENADOR,
    SECRETARIO;

    public boolean podeAnalisar(TipoHoras tipo) {
        if (this == COORDENADOR) {
            return true;
        }
        if (tipo == null) {
            return false;
        }
        switch (this) {
            case COMISSAO_EXTENSAO:
                return tipo == TipoHoras.EXTENSAO;
            case COMISSAO_COMPLEMENTAR:
                return tipo == TipoHoras.COMPLEMENTAR;
            case COMISSAO_ESTAGIO:
                return tipo == TipoHoras.ESTAGIO;
            default:
                return false;
        }
    }

    public boolean temFilaDeAnalise() {
        for (TipoHoras tipo : TipoHoras.values()) {
            if (podeAnalisar(tipo)) {
                return true;
            }
        }
        return false;
    }

    public boolean podeConsultarGeral() {
        return this == COORDENADOR || this == SECRETARIO;
    }

    public boolean podeGerirCancelamentos() {
        return this == COORDENADOR;
    }

    public boolean podeDecidirComoColegiado() {
        return this == COORDENADOR;
    }

    public boolean podeVisualizar(Solicitacao solicitacao) {
        if (solicitacao == null || solicitacao.getStatus() == StatusSolicitacao.CRIADA) {
            return false;
        }
        if (podeConsultarGeral()) {
            return true;
        }
        return solicitacao.getStatus() != StatusSolicitacao.CANCELADA
                && podeAnalisar(solicitacao.getTipoHoras());
    }
}