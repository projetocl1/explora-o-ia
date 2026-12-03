"""Vertente A — gera um resumo curto a partir de uma tabela de observações.

Só leitura e offline: não vai à internet, não usa chaves, não compra nem vende.
Uso:  python A-acompanhar/resumo.py A-acompanhar/dados.exemplo.csv
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))

from comum.dados import ler_csv  # noqa: E402

MAX_LINHAS = 5
AVISO = "Não é aconselhamento financeiro. A IA e os dados podem estar errados: confirma na fonte."


def gerar_resumo(observacoes, rejeitadas=(), max_linhas=MAX_LINHAS) -> str:
    """Devolve o resumo em texto: no máximo `max_linhas` factos, cada um com fonte e data."""
    # Mais recentes primeiro; em caso de empate mantém a ordem original.
    ordenadas = sorted(observacoes, key=lambda o: o.data, reverse=True)
    mostradas = ordenadas[:max_linhas]
    por_mostrar = len(ordenadas) - len(mostradas)

    linhas = ["Resumo (factos com fonte e data)"]
    if not mostradas:
        linhas.append("- Sem observações válidas.")
    for obs in mostradas:
        linhas.append(f"- {obs.linha()}")
    if por_mostrar > 0:
        linhas.append(f"(+{por_mostrar} observações não mostradas)")
    if rejeitadas:
        linhas.append(f"Recusadas por falta de fonte ou data: {len(rejeitadas)}")
    linhas.append(AVISO)
    return "\n".join(linhas)


def main(argv=None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) != 1:
        print("Uso: python A-acompanhar/resumo.py <ficheiro.csv>")
        return 2
    validas, rejeitadas = ler_csv(argv[0])
    print(gerar_resumo(validas, rejeitadas))
    for numero, motivo in rejeitadas:
        print(f"  linha {numero} recusada: {motivo}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
