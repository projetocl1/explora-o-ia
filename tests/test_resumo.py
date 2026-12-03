import os
from datetime import date

from comum.dados import Observacao, ler_csv
from resumo import AVISO, gerar_resumo, main

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXEMPLO = os.path.join(RAIZ, "A-acompanhar", "dados.exemplo.csv")


def _obs(ativo, dia):
    return Observacao(ativo, "variação", "+1%", "teste", date(2026, 12, dia))


def test_resumo_nunca_passa_do_maximo_de_factos():
    obs = [_obs(f"A{i}", 1 + i % 20) for i in range(12)]
    texto = gerar_resumo(obs)
    factos = [l for l in texto.splitlines() if l.startswith("- ")]
    assert len(factos) == 5
    assert "+7 observações não mostradas" in texto


def test_resumo_mostra_os_mais_recentes_primeiro():
    texto = gerar_resumo([_obs("VELHO", 1), _obs("NOVO", 9)])
    assert texto.index("NOVO") < texto.index("VELHO")


def test_resumo_inclui_sempre_o_aviso_e_nunca_diz_comprar_ou_vender():
    texto = gerar_resumo([_obs("A", 1)])
    assert AVISO in texto
    corpo = texto.replace(AVISO, "").lower()
    assert "comprar" not in corpo and "vender" not in corpo


def test_resumo_sem_dados_nao_inventa_nada():
    texto = gerar_resumo([])
    assert "Sem observações válidas." in texto


def test_resumo_conta_as_recusadas():
    texto = gerar_resumo([_obs("A", 1)], rejeitadas=[(3, "falta fonte")])
    assert "Recusadas por falta de fonte ou data: 1" in texto


def test_dados_de_exemplo_tem_duas_linhas_recusadas():
    validas, rejeitadas = ler_csv(EXEMPLO)
    assert len(validas) == 6
    assert len(rejeitadas) == 2


def test_main_corre_com_o_exemplo(capsys):
    assert main([EXEMPLO]) == 0
    saida = capsys.readouterr().out
    assert "EXEMPLO-C" in saida
    assert "linha 8 recusada" in saida


def test_main_sem_argumentos_devolve_erro(capsys):
    assert main([]) == 2
