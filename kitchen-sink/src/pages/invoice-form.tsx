// Tela de produto "Nova fatura": formulário longo, em seções, com itens repetíveis,
// validação no envio (error-summary.md) e resumo ao lado.
import { useState, type FormEvent } from "react";
import { Plus, Trash2 } from "lucide-react";
import { PageHeader } from "../ds/page-header";
import { Breadcrumb } from "../ds/breadcrumb";
import { Section } from "../ds/heading";
import { FormField, Fieldset } from "../ds/form-field";
import { Input, Textarea } from "../ds/input";
import { Combobox } from "../ds/combobox";
import { DateField, type ParsedDate } from "../ds/date-field";
import { Checkbox, RadioCard } from "../ds/checkbox-radio";
import { Button, ButtonLink, IconButton } from "../ds/button";
import { ErrorSummary, type FormError } from "../ds/error-summary";
import { useToast } from "../ds/toast";
import { brl } from "../demo";
import { HOJE, clientes, dataBr, diasEntre } from "./invoice-data";

interface Item { key: number; descricao: string; qtd: string; valor: string }

/** "1.234,56" → 1234.56; vazio ou inválido → NaN. */
const dinheiro = (t: string) => (t.trim() ? Number(t.replace(/\s|R\$/g, "").replace(/\./g, "").replace(",", ".")) : NaN);
const inteiro = (t: string) => (/^\d+$/.test(t.trim()) ? Number(t) : NaN);
const emailOk = (t: string) => /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(t.trim());

const opcoesCliente = clientes.map((c) => ({ id: c.cnpj, label: c.nome, detail: c.cnpj }));

export function InvoiceForm() {
  const toast = useToast();
  const [cliente, setCliente] = useState<string | null>(null);
  const [email, setEmail] = useState("");
  const [itens, setItens] = useState<Item[]>([{ key: 1, descricao: "", qtd: "1", valor: "" }]);
  const [proxima, setProxima] = useState(2);
  const [vencimento, setVencimento] = useState<string | null>(null);
  const [vencParsed, setVencParsed] = useState<ParsedDate>({ ok: false, reason: "empty" });
  const [forma, setForma] = useState("pix");
  const [lembrete, setLembrete] = useState(true);
  const [obs, setObs] = useState("");

  const [submitErrors, setSubmitErrors] = useState<FormError[]>([]);
  const [fieldErrors, setFieldErrors] = useState<Record<string, string | undefined>>({});
  const [submitCount, setSubmitCount] = useState(0);

  const escolherCliente = (id: string | null) => {
    setCliente(id);
    const c = clientes.find((x) => x.cnpj === id);
    if (c) setEmail(c.email); // preenche, o usuário pode trocar
  };
  const mudarItem = (key: number, campo: keyof Omit<Item, "key">, v: string) =>
    setItens((l) => l.map((i) => (i.key === key ? { ...i, [campo]: v } : i)));

  const total = itens.reduce((s, i) => {
    const q = inteiro(i.qtd), v = dinheiro(i.valor);
    return Number.isFinite(q) && Number.isFinite(v) ? s + q * v : s;
  }, 0);
  const nomeCliente = clientes.find((c) => c.cnpj === cliente)?.nome;

  const validar = (): FormError[] => {
    const e: FormError[] = [];
    if (!cliente) e.push({ target: "cliente", message: "Escolha o cliente" });
    if (!email.trim()) e.push({ target: "email", message: "Informe o e-mail de cobrança" });
    else if (!emailOk(email)) e.push({ target: "email", message: "Digite um e-mail válido, por exemplo financeiro@empresa.com.br" });
    itens.forEach((i, n) => {
      const pos = n + 1;
      if (!i.descricao.trim()) e.push({ target: `item-${i.key}-descricao`, message: `Item ${pos}: informe a descrição` });
      const q = inteiro(i.qtd);
      if (!Number.isFinite(q) || q < 1) e.push({ target: `item-${i.key}-qtd`, message: `Item ${pos}: a quantidade deve ser um número inteiro a partir de 1` });
      const v = dinheiro(i.valor);
      if (!i.valor.trim()) e.push({ target: `item-${i.key}-valor`, message: `Item ${pos}: informe o valor unitário` });
      else if (!Number.isFinite(v) || v <= 0) e.push({ target: `item-${i.key}-valor`, message: `Item ${pos}: digite o valor em reais, por exemplo 1.250,00` });
    });
    if (!vencParsed.ok) {
      e.push({
        target: "vencimento",
        message: vencParsed.reason === "empty" ? "Informe a data de vencimento"
          : vencParsed.reason === "format" ? "Digite a data de vencimento no formato dd/mm/aaaa, por exemplo 25/12/2026"
          : "A data de vencimento não existe. Confira o dia e o mês",
      });
    } else if (vencimento && vencimento < HOJE) {
      e.push({ target: "vencimento", message: "A data de vencimento deve ser hoje ou depois" });
    }
    return e;
  };

  const enviar = (ev: FormEvent) => {
    ev.preventDefault();
    const found = validar();
    setSubmitErrors(found);
    setFieldErrors(Object.fromEntries(found.map((x) => [x.target, x.message])));
    setSubmitCount((n) => n + 1);
    if (found.length === 0) toast.show({ message: `Fatura emitida para ${nomeCliente} (demonstração)`, tone: "success" });
  };

  return (
    <>
      <PageHeader
        title="Nova fatura"
        breadcrumb={
          <Breadcrumb items={[{ label: "Faturamento", href: "#/faturas" }, { label: "Faturas", href: "#/faturas" }, { label: "Nova fatura" }]} />
        }
        description="A fatura é enviada por e-mail ao cliente quando você emite."
      />

      <div className="grid items-start gap-8 lg:grid-cols-[minmax(0,var(--container-form))_20rem]">
        <form id="nova-fatura" noValidate onSubmit={enviar} className="flex min-w-0 flex-col gap-10">
          <ErrorSummary errors={submitErrors} submitCount={submitCount} />

          <Section heading="Cliente" headingSize="xl">
            <Combobox
              id="cliente" label="Cliente" hint="Digite o nome ou o CNPJ" required
              options={opcoesCliente} value={cliente} onChange={escolherCliente} error={fieldErrors.cliente}
            />
            <FormField id="email" label="E-mail de cobrança" hint="Preenchido com o e-mail do cliente; pode trocar" required error={fieldErrors.email}>
              <Input type="email" autoComplete="off" value={email} onChange={(e) => setEmail(e.target.value)} />
            </FormField>
          </Section>

          <Section heading="Itens" headingSize="xl" description="Valores em reais. O total é calculado ao lado.">
            <ol role="list" className="flex flex-col gap-4">
              {itens.map((i, n) => (
                <li key={i.key}>
                  <Fieldset legend={`Item ${n + 1}`}>
                    <div className="grid gap-4 sm:grid-cols-[minmax(0,1fr)_6rem] md:grid-cols-[minmax(0,1fr)_6rem_10rem_auto] md:items-end">
                      <FormField id={`item-${i.key}-descricao`} label="Descrição" required error={fieldErrors[`item-${i.key}-descricao`]}>
                        <Input value={i.descricao} onChange={(e) => mudarItem(i.key, "descricao", e.target.value)} />
                      </FormField>
                      <FormField id={`item-${i.key}-qtd`} label="Quantidade" required error={fieldErrors[`item-${i.key}-qtd`]}>
                        <Input inputMode="numeric" value={i.qtd} onChange={(e) => mudarItem(i.key, "qtd", e.target.value)} />
                      </FormField>
                      <FormField id={`item-${i.key}-valor`} label="Valor unitário" required error={fieldErrors[`item-${i.key}-valor`]}>
                        <Input inputMode="decimal" prefix="R$" value={i.valor} onChange={(e) => mudarItem(i.key, "valor", e.target.value)} />
                      </FormField>
                      {itens.length > 1 && (
                        <IconButton
                          label={`Remover item ${n + 1}`}
                          icon={<Trash2 />}
                          onClick={() => setItens((l) => l.filter((x) => x.key !== i.key))}
                        />
                      )}
                    </div>
                  </Fieldset>
                </li>
              ))}
            </ol>
            <div>
              <Button
                iconStart={<Plus />}
                onClick={() => { setItens((l) => [...l, { key: proxima, descricao: "", qtd: "1", valor: "" }]); setProxima((k) => k + 1); }}
              >
                Adicionar item
              </Button>
            </div>
          </Section>

          <Section heading="Cobrança" headingSize="xl">
            <FormField id="vencimento" label="Data de vencimento" hint="dd/mm/aaaa, por exemplo 25/12/2026" required error={fieldErrors.vencimento}>
              <DateField
                value={vencimento}
                calendar
                min={HOJE}
                onChange={(iso, parsed) => { setVencimento(iso); setVencParsed(parsed); }}
              />
            </FormField>
            <Fieldset legend="Forma de pagamento" required>
              <div className="grid gap-3 sm:grid-cols-2">
                <RadioCard name="forma" value="pix" label="Pix" description="Compensa na hora. QR Code no e-mail e no PDF." checked={forma === "pix"} onChange={() => setForma("pix")} />
                <RadioCard name="forma" value="boleto" label="Boleto" description="Compensa em até 3 dias úteis." checked={forma === "boleto"} onChange={() => setForma("boleto")} />
              </div>
            </Fieldset>
            <Checkbox
              label="Enviar lembrete automático"
              description="3 dias após o vencimento, se a fatura não estiver paga."
              checked={lembrete}
              onChange={(e) => setLembrete(e.target.checked)}
            />
          </Section>

          <Section heading="Observações" headingSize="xl">
            <FormField id="obs" label="Observações na fatura" hint="Opcional. Aparece no PDF, abaixo dos itens. Até 500 caracteres.">
              <Textarea rows={4} maxLength={500} value={obs} onChange={(e) => setObs(e.target.value)} />
            </FormField>
          </Section>

          <div className="flex flex-wrap gap-3 border-t border-line-subtle pt-6">
            <Button type="submit" variant="primary">Emitir fatura</Button>
            <Button onClick={() => toast.show({ message: "Rascunho salvo (demonstração)" })}>Salvar rascunho</Button>
            <ButtonLink href="#/faturas" variant="ghost">Cancelar</ButtonLink>
          </div>
        </form>

        <aside aria-labelledby="resumo-fatura" className="flex flex-col gap-4 rounded-container border border-line-subtle bg-surface p-(--space-card) lg:sticky lg:top-[calc(var(--sticky-top)+2rem)]">
          <h2 id="resumo-fatura" className="text-lg font-semibold text-fg">Resumo</h2>
          <dl className="flex flex-col gap-3 text-sm">
            <div className="flex flex-col gap-0.5">
              <dt className="text-fg-secondary">Cliente</dt>
              <dd className="text-fg">{nomeCliente ?? "Não escolhido"}</dd>
            </div>
            <div className="flex flex-col gap-0.5">
              <dt className="text-fg-secondary">Vencimento</dt>
              <dd className="text-fg tabular-nums">
                {vencimento ? `${dataBr(vencimento)} (em ${diasEntre(HOJE, vencimento)} dias)` : "Não informado"}
              </dd>
            </div>
            <div className="flex flex-col gap-0.5">
              <dt className="text-fg-secondary">Itens</dt>
              <dd className="text-fg tabular-nums">{itens.length}</dd>
            </div>
            <div className="flex flex-col gap-0.5 border-t border-line-subtle pt-3">
              <dt className="text-fg-secondary">Total</dt>
              <dd className="text-2xl font-semibold text-fg tabular-nums">{brl.format(total)}</dd>
            </div>
          </dl>
        </aside>
      </div>
    </>
  );
}
