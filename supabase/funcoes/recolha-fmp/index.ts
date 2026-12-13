// Cópia da função "recolha-fmp" (versão 1, publicada no Supabase "Bolsa" a 2026-12-13).
// O código vive aqui; o Supabase corre-o. Mudar aqui e voltar a publicar, nunca só lá.
// Segredos: nenhum neste ficheiro. A chave lê-se dos segredos do Supabase (nome em fontes.config.segredo).

import { createClient } from "jsr:@supabase/supabase-js@2";

// Recolha generica: le a fonte e os parametros da base, sem nomes escritos aqui.
// Corpo (JSON): { fonte, modo: "teste" | "carga", desde?: indice, lote?: n, apenas?: [codigos] }

const BASE = "https://financialmodelingprep.com/stable";
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { "Content-Type": "application/json" } });

async function pedir(caminho: string, params: Record<string, string>, chave: string, contador: { n: number }) {
  contador.n++;
  const url = new URL(`${BASE}/${caminho}`);
  for (const [k, v] of Object.entries(params)) url.searchParams.set(k, v);
  url.searchParams.set("apikey", chave);
  const r = await fetch(url, { signal: AbortSignal.timeout(20000) });
  if (!r.ok) throw new Error(`FMP ${caminho} respondeu ${r.status}`);
  return await r.json();
}

Deno.serve(async (req: Request) => {
  let corpo: any = {};
  try { corpo = await req.json(); } catch { /* corpo vazio */ }
  const nomeFonte = corpo.fonte ?? "fmp_precos_estudo_eventos";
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

  let q = sb.from("itens").select("id,codigo,nome,dados").eq("projeto_id", fonte.projeto_id)
    .eq("tipo", P.universo.tipo_item).eq("ativo", true).contains("dados", P.universo.filtro_dados).order("codigo");
  const { data: todos, error: eI } = await q;
  if (eI) return json({ erro: eI.message }, 500);
  let itens = todos ?? [];
  if (Array.isArray(corpo.apenas)) itens = itens.filter((i) => corpo.apenas.includes(i.codigo));
  const desde = Number(corpo.desde ?? 0);
  const lote = Number(corpo.lote ?? (modo === "teste" ? 1 : itens.length));
  itens = itens.slice(desde, desde + lote);
  if (itens.length === 0) return json({ erro: "nenhum item no universo" }, 404);

  const maxChamadas = Number(cfg.max_chamadas_por_corrida ?? 60);
  if (itens.length * 2 > maxChamadas) return json({ erro: `lote pede ${itens.length * 2} chamadas, limite ${maxChamadas}` }, 429);

  const hoje = new Date();
  const ate = hoje.toISOString().slice(0, 10);
  const de = new Date(hoje.getTime() - P.historico_anos * 365.25 * 864e5).toISOString().slice(0, 10);

  const { data: exec } = await sb.from("execucoes").insert({ fonte_id: fonte.id, estado: "a_correr" }).select("id").single();
  const contador = { n: 0 };
  const resumo: any[] = [];
  let linhasTotal = 0;
  let erroGeral: string | null = null;

  for (const it of itens) {
    const r: any = { codigo: it.codigo, precos: 0, rejeitadas: 0, resultados: 0 };
    try {
      const precos = await pedir(cfg.endpoint_precos, { symbol: it.codigo, from: de, to: ate }, chave, contador);
      if (!Array.isArray(precos)) throw new Error("resposta de precos invalida");
      const bons: any[] = [];
      for (const p of precos) {
        const okData = typeof p.date === "string" && /^\d{4}-\d{2}-\d{2}$/.test(p.date);
        const okPreco = typeof p.price === "number" && p.price > 0;
        const okVol = p.volume == null || (typeof p.volume === "number" && p.volume >= 0);
        if (okData && okPreco && okVol) bons.push({ item_id: it.id, data: p.date, valor: p.price, unidade: "USD", fonte: "fmp", dados: { volume: p.volume ?? null } });
        else r.rejeitadas++;
      }
      if (modo === "carga") {
        for (let i = 0; i < bons.length; i += 500) {
          const { error } = await sb.from("registos").upsert(bons.slice(i, i + 500), { onConflict: "item_id,data,fonte" });
          if (error) throw new Error(error.message);
        }
      }
      r.precos = bons.length;
      r.primeira = bons.length ? bons.map((b) => b.data).sort()[0] : null;
      r.ultima = bons.length ? bons.map((b) => b.data).sort().at(-1) : null;
      linhasTotal += bons.length;

      await sleep(cfg.pausa_ms ?? 300);
      const res = await pedir(cfg.endpoint_resultados, { symbol: it.codigo, limit: "40" }, chave, contador);
      const linhasAg = (Array.isArray(res) ? res : []).filter((e) => typeof e.date === "string" && /^\d{4}-\d{2}-\d{2}$/.test(e.date)).map((e) => ({
        projeto_id: fonte.projeto_id, item_id: it.id, tipo: "resultados",
        titulo: `Resultados trimestrais ${it.codigo}`, titulo_neutro: `Resultados trimestrais ${it.codigo}`,
        data: e.date, confirmado: e.epsActual != null, importancia: 2, fonte: "fmp", no_calendario: true,
      }));
      if (modo === "carga") {
        await sb.from("agenda").delete().eq("item_id", it.id).eq("tipo", "resultados").eq("fonte", "fmp");
        if (linhasAg.length) {
          const { error } = await sb.from("agenda").insert(linhasAg);
          if (error) throw new Error(error.message);
        }
      }
      r.resultados = linhasAg.length;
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
    const { count } = await sb.from("registos").select("id", { count: "exact", head: true }).in("item_id", ids).eq("fonte", "fmp");
    verificacao = { linhas_na_base_para_este_lote: count, linhas_recebidas: linhasTotal };
  }

  const estado = erroGeral ? "erro" : "ok";
  if (exec?.id) await sb.from("execucoes").update({ fim: new Date().toISOString(), estado, linhas: modo === "carga" ? linhasTotal : 0, erro: erroGeral }).eq("id", exec.id);
  if (modo === "carga") await sb.from("fontes").update({ ultima_execucao: new Date().toISOString(), ultimo_estado: estado }).eq("id", fonte.id);

  return json({ modo, estado, chamadas_fmp: contador.n, itens: resumo, verificacao });
});
