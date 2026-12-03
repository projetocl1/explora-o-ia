from datetime import date

import pytest

from comum.dados import DadoInvalido, Observacao, ler_csv


def _obs(**mudancas):
    base = dict(
        ativo="X", descricao="variação", valor="+1%", fonte="teste", data=date(2026, 12, 1)
    )
    base.update(mudancas)
    return Observacao(**base)


def test_observacao_valida_tem_fonte_e_data_na_linha():
    linha = _obs().linha()
    assert "fonte: teste" in linha
    assert "2026-12-01" in linha


@pytest.mark.parametrize("campo", ["ativo", "descricao", "valor", "fonte"])
def test_campo_vazio_e_recusado(campo):
    with pytest.raises(DadoInvalido):
        _obs(**{campo: "  "})


def test_sem_data_e_recusado():
    with pytest.raises(DadoInvalido):
        _obs(data=None)


def test_ler_csv_separa_validas_de_rejeitadas(tmp_path):
    ficheiro = tmp_path / "d.csv"
    ficheiro.write_text(
        "ativo,descricao,valor,fonte,data\n"
        "A,preço,10,fonte1,2026-12-01\n"
        "B,preço,11,,2026-12-01\n"
        "C,preço,12,fonte1,\n"
        "D,preço,13,fonte1,01/12/2026\n",
        encoding="utf-8",
    )
    validas, rejeitadas = ler_csv(str(ficheiro))
    assert [o.ativo for o in validas] == ["A"]
    assert [n for n, _ in rejeitadas] == [3, 4, 5]
