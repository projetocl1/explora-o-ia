// Função "recolha-tiingo": preços diários (ajustados) da Tiingo para as ações de um estudo.
// O código vive aqui; o Supabase corre-o. Mudar aqui e voltar a publicar, nunca só lá.
// Segredos: nenhum neste ficheiro. A chave lê-se dos segredos do Supabase (nome em fontes.config.segredo).
// Limites do plano grátis (por confirmar): 50 pedidos por hora, 1000 por dia. Um pedido = uma ação.
//
// Corpo (JSON): { fonte?, modo: "teste" | "carga", desde?: indice, lote?: n, apenas?: [codigos] }
//   teste: pede os preços mas não grava nada.  carga: grava em registos (fonte "tiingo").

import { createClient } from "jsr:@supabase/supabase-js@2";

const BASE = "https://api.tiingo.com/tiingo/daily";
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { "Content-Type": "application/json" } });

Deno.serve(async (req: Request) => {
  let corpo: any = {};
  try { corpo = await req.json(); } catch { /* corpo vazio */ }
  const nomeFonte = corpo.fonte ?? "tiingo_precos_estudo_eventos";
  const modo = corpo.modo ?? "teste";
  if (!["teste", "carga"].includes(modo)) return json({ erro: "modo invalido" }, 400);

  const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

  const { data: fonte, error: eF } = await sb.from("fontes").select("*").eq("nome", nomeFonte).single();
  if (eF || !fonte) return json({ erro: `fonte nao encontrada: ${nomeFonte}` }, 404);
  const cfg = fonte.config;
  const chave = Deno.env.get(cfg.segredo);
  if (!chave) return json({ erro: `falta o segredo ${cfg.segredo} no Supabase` }, 412);

  const { data: par } = await sb.from("configuracao").select("valor").eq("chave", cfg.parametros_em).single();
  if (!par) return json({ erro: "parametros nao encontrados" }, 404);
  const P = par.valor;

  const { data: todos, error: eI } = await sb.from("itens").select("id,codigo").eq("projeto_id", fonte.projeto_id)
    .eq("tipo", P.universo.tipo_item).eq("ativo", true).contains("dados", P.universo.filtro_dados).order("codigo");
  if (eI) return json({ erro: eI.message }, 500);
  let itens = todos ?? [];
  if (Array.isArray(corpo.apenas)) itens = itens.filter((i) => corpo.apenas.includes(i.codigo));
  const desde = Number(corpo.desde ?? 0);
  const lote = Number(corpo.lote ?? (modo === "teste" ? 1 : itens.length));
  itens = itens.slice(desde, desde + lote);
  if (itens.length === 0) return json({ erro: "nenhum item no universo" }, 404);

  const maxChamadas = Number(cfg.max_chamadas_por_corrida ?? 25);
  if (itens.length > maxChamadas) return json({ erro: `lote pede ${itens.length} chamadas, limite ${maxChamadas}` }, 429);

  const hoje = new Date();
  const ate = hoje.toISOString().slice(0, 10);
  const de = new Date(hoje.getTime() - P.historico_anos * 365.25 * 864e5).toISOString().slice(0, 10);

  const { data: exec } = await sb.from("execucoes").insert({ fonte_id: fonte.id, estado: "a_correr" }).select("id").single();
  const resumo: any[] = [];
  let chamadas = 0;
  let linhasTotal = 0;
  let erroGeral: string | null = null;

  for (const it of itens) {
    const r: any = { codigo: it.codigo, precos: 0, rejeitadas: 0 };
    try {
      chamadas++;
      const url = `${BASE}/${encodeURIComponent(it.codigo)}/prices?startDate=${de}&endDate=${ate}`;
      const resp = await fetch(url, {
        headers: { Authorization: `Token ${chave}`, "Content-Type": "application/json" },
        signal: AbortSignal.timeout(20000),
      });
      if (!resp.ok) throw new Error(`Tiingo respondeu ${resp.status}`);
      const precos = await resp.json();
      if (!Array.isArray(precos)) throw new Error("resposta de precos invalida");
      const bons: any[] = [];
      for (const p of precos) {
        const data = typeof p.date === "string" ? p.date.slice(0, 10) : "";
        const okData = /^\d{4}-\d{2}-\d{2}$/.test(data);
        const okPreco = typeof p.adjClose === "number" && p.adjClose > 0;
        const okVol = p.volume == null || (typeof p.volume === "number" && p.volume >= 0);
        if (okData && okPreco && okVol) {
          bons.push({ item_id: it.id, data, valor: p.adjClose, unidade: "USD", fonte: "tiingo",
            dados: { fecho: p.close ?? null, volume: p.volume ?? null, volume_ajustado: p.adjVolume ?? null,
                     dividendo: p.divCash ?? 0, desdobramento: p.splitFactor ?? 1 } });
        } else r.rejeitadas++;
      }
      if (modo === "carga") {
        for (let i = 0; i < bons.length; i += 500) {
          const { error } = await sb.from("registos").upsert(bons.slice(i, i + 500), { onConflict: "item_id,data,fonte" });
          if (error) throw new Error(error.message);
        }
      }
      r.precos = bons.length;
      r.primeira = bons.length ? bons[0].data : null;
      r.ultima = bons.length ? bons[bons.length - 1].data : null;
      linhasTotal += bons.length;
    } catch (e) {
      r.erro = String((e as Error).message ?? e);
      erroGeral = erroGeral ?? r.erro;
    }
    resumo.push(r);
    await sleep(cfg.pausa_ms ?? 300);
  }

  // Verificar depois de gravar
  let verificacao: any = null;
  if (modo === "carga") {
    const ids = itens.map((i) => i.id);
    const { count } = await sb.from("registos").select("id", { count: "exact", head: true }).in("item_id", ids).eq("fonte", "tiingo");
    verificacao = { linhas_na_base_para_este_lote: count, linhas_recebidas: linhasTotal };
  }

  const estado = erroGeral ? "erro" : "ok";
  if (exec?.id) await sb.from("execucoes").update({ fim: new Date().toISOString(), estado, linhas: modo === "carga" ? linhasTotal : 0, erro: erroGeral }).eq("id", exec.id);
  if (modo === "carga") await sb.from("fontes").update({ ultima_execucao: new Date().toISOString(), ultimo_estado: estado }).eq("id", fonte.id);

  return json({ modo, estado, chamadas_tiingo: chamadas, itens: resumo, verificacao });
});
