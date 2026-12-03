"""Regra de ouro do projeto: número sem fonte e data não entra.

Uma Observacao é um facto com ativo, descrição, valor, fonte e data.
Se faltar a fonte ou a data, é recusada. Exemplo do dia a dia: um recibo
sem data e sem loja não serve para provar nada.
"""
import csv
from dataclasses import dataclass
from datetime import date


class DadoInvalido(ValueError):
    """Observação recusada (por exemplo, sem fonte ou sem data)."""


@dataclass(frozen=True)
class Observacao:
    ativo: str
    descricao: str
    valor: str
    fonte: str
    data: date

    def __post_init__(self):
        for campo in ("ativo", "descricao", "valor", "fonte"):
            if not str(getattr(self, campo)).strip():
                raise DadoInvalido(f"falta o campo '{campo}'")
        if not isinstance(self.data, date):
            raise DadoInvalido("falta a data (formato AAAA-MM-DD)")

    def linha(self) -> str:
        return (
            f"{self.ativo}: {self.descricao} {self.valor} "
            f"(fonte: {self.fonte}, {self.data.isoformat()})"
        )


def _para_observacao(registo: dict) -> Observacao:
    texto_data = (registo.get("data") or "").strip()
    if not texto_data:
        raise DadoInvalido("falta a data (formato AAAA-MM-DD)")
    try:
        data = date.fromisoformat(texto_data)
    except ValueError:
        raise DadoInvalido(f"data inválida: '{texto_data}' (usar AAAA-MM-DD)")
    return Observacao(
        ativo=(registo.get("ativo") or "").strip(),
        descricao=(registo.get("descricao") or "").strip(),
        valor=(registo.get("valor") or "").strip(),
        fonte=(registo.get("fonte") or "").strip(),
        data=data,
    )


def ler_csv(caminho: str):
    """Lê um CSV e devolve (validas, rejeitadas).

    rejeitadas é uma lista de (número_da_linha, motivo).
    O número da linha conta o cabeçalho como linha 1.
    """
    validas, rejeitadas = [], []
    with open(caminho, newline="", encoding="utf-8") as ficheiro:
        for numero, registo in enumerate(csv.DictReader(ficheiro), start=2):
            try:
                validas.append(_para_observacao(registo))
            except DadoInvalido as erro:
                rejeitadas.append((numero, str(erro)))
    return validas, rejeitadas
