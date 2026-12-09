// Dados fictícios de faturamento, compartilhados pelas telas de produto.
// Determinísticos (semente fixa) e com "hoje" fixo, para a auditoria comparar capturas.
import type { BadgeTone } from "../ds/badge";

/* ----------------------------------------------------------------------------
   Dados
   ---------------------------------------------------------------------------- */
export const HOJE = "2026-12-09";
export type Status = "Paga" | "Em aberto" | "Atrasada";

export interface Cliente { nome: string; cnpj: string; email: string; cidade: string }
export interface Fatura {
  id: string; cliente: Cliente; emissao: string; vencimento: string; valor: number;
  status: Status; pagaEm?: string; forma: "Boleto" | "Pix";
}

export const clientes: Cliente[] = [
  { nome: "Padaria Estrela Ltda.", cnpj: "12.345.678/0001-90", email: "financeiro@padariaestrela.com.br", cidade: "Campinas, SP" },
  { nome: "Oficina Rodrigues", cnpj: "23.456.789/0001-01", email: "contato@oficinarodrigues.com.br", cidade: "Belo Horizonte, MG" },
  { nome: "Clínica Bem Viver", cnpj: "34.567.890/0001-12", email: "adm@clinicabemviver.com.br", cidade: "Curitiba, PR" },
  { nome: "Mercado São Jorge", cnpj: "45.678.901/0001-23", email: "compras@mercadosaojorge.com.br", cidade: "Salvador, BA" },
  { nome: "Escola Aprender", cnpj: "56.789.012/0001-34", email: "secretaria@escolaaprender.com.br", cidade: "Recife, PE" },
  { nome: "Farmácia Vida Plena", cnpj: "67.890.123/0001-45", email: "financeiro@vidaplena.com.br", cidade: "Porto Alegre, RS" },
  { nome: "Construtora Alicerce S.A.", cnpj: "78.901.234/0001-56", email: "contas@alicerce.com.br", cidade: "São Paulo, SP" },
  { nome: "Pet Shop Amigo Fiel", cnpj: "89.012.345/0001-67", email: "amigofiel@petshop.com.br", cidade: "Goiânia, GO" },
  { nome: "Estúdio Movimento Pilates", cnpj: "90.123.456/0001-78", email: "ola@estudiomovimento.com.br", cidade: "Florianópolis, SC" },
  { nome: "Transportadora Rota Sul", cnpj: "01.234.567/0001-89", email: "faturas@rotasul.com.br", cidade: "Joinville, SC" },
  { nome: "Restaurante Sabor da Terra", cnpj: "11.222.333/0001-44", email: "gerencia@sabordaterra.com.br", cidade: "Fortaleza, CE" },
  { nome: "Contabilidade Exata", cnpj: "22.333.444/0001-55", email: "atendimento@exata.cnt.br", cidade: "Ribeirão Preto, SP" },
];

export const iso = (t: number) => new Date(t).toISOString().slice(0, 10);
export const tempo = (d: string) => Date.UTC(+d.slice(0, 4), +d.slice(5, 7) - 1, +d.slice(8, 10));
export const somaDias = (d: string, n: number) => iso(tempo(d) + n * 86_400_000);
export const diasEntre = (a: string, b: string) => Math.round((tempo(b) - tempo(a)) / 86_400_000);
export const dataBr = (d: string) => d.split("-").reverse().join("/");

/** Gerador pseudoaleatório com semente: a mesma lista em todo carregamento e na auditoria. */
function gerador(semente: number) {
  let s = semente;
  return () => ((s = (s * 1_103_515_245 + 12_345) % 2_147_483_648) / 2_147_483_648);
}

export const faturas: Fatura[] = (() => {
  const r = gerador(7);
  return Array.from({ length: 48 }, (_, i) => {
    const emissao = somaDias("2026-09-01", Math.floor(i * 2.1) + Math.floor(r() * 2));
    const vencimento = somaDias(emissao, [10, 15, 30][Math.floor(r() * 3)]);
    const valor = Math.round((300 + r() * 9_700) * 100) / 100;
    const vencida = vencimento < HOJE;
    const paga = vencida ? r() < 0.82 : r() < 0.15;
    const status: Status = paga ? "Paga" : vencida ? "Atrasada" : "Em aberto";
    const pagaEm = paga ? somaDias(vencimento, -Math.floor(r() * 6)) : undefined;
    return {
      id: String(1201 + i), cliente: clientes[Math.floor(r() * clientes.length)], emissao, vencimento, valor, status,
      pagaEm: pagaEm && pagaEm > HOJE ? HOJE : pagaEm, forma: r() < 0.6 ? "Pix" : "Boleto",
    };
  });
})();

export const tom: Record<Status, BadgeTone> = { Paga: "success", "Em aberto": "info", Atrasada: "danger" };
export const meses = [
  { id: "2026-12", label: "Dezembro de 2026" },
  { id: "2026-11", label: "Novembro de 2026" },
  { id: "2026-10", label: "Outubro de 2026" },
  { id: "2026-09", label: "Setembro de 2026" },
];
export const POR_PAGINA = 12;
export const plural = (n: number, um: string, varios: string) => `${n} ${n === 1 ? um : varios}`;

