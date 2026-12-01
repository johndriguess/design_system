import { useState, type FormEvent } from "react";
import { Search } from "lucide-react";
import { today, getLocalTimeZone } from "@internationalized/date";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { FormField, Fieldset } from "../ds/form-field";
import { Input, Textarea } from "../ds/input";
import { Select } from "../ds/select";
import { Checkbox, Radio, RadioCard } from "../ds/checkbox-radio";
import { Switch } from "../ds/switch";
import { Combobox, type ComboboxOption } from "../ds/combobox";
import { DateField, type ParsedDate } from "../ds/date-field";
import { FileUpload, type UploadItem } from "../ds/file-upload";
import { ErrorSummary, type FormError } from "../ds/error-summary";
import { Button } from "../ds/button";
import { useToast } from "../ds/toast";
import { Demo, Row } from "../demo";

const bancos: ComboboxOption[] = [
  { id: "001", label: "Banco do Brasil", detail: "001" },
  { id: "033", label: "Santander", detail: "033" },
  { id: "104", label: "Caixa Econômica Federal", detail: "104" },
  { id: "237", label: "Bradesco", detail: "237" },
  { id: "260", label: "Nubank", detail: "260" },
  { id: "341", label: "Itaú Unibanco", detail: "341" },
  { id: "756", label: "Sicoob", detail: "756" },
];

const hojeIso = today(getLocalTimeZone()).toString();

function mensagemDeData(parsed: ParsedDate | null, nome: string): string | undefined {
  if (!parsed || parsed.ok) return undefined;
  if (parsed.reason === "empty") return `Informe ${nome}`;
  if (parsed.reason === "format") return `Digite ${nome} no formato dd/mm/aaaa, por exemplo 25/12/2026`;
  return `${nome[0].toUpperCase()}${nome.slice(1)} não existe. Confira o dia e o mês`;
}

/** Formulário completo: valida no envio, resume os erros e move o foco (error-summary.md). */
function CadastroForm() {
  const toast = useToast();
  const [cpf, setCpf] = useState("");
  const [banco, setBanco] = useState<string | null>(null);
  const [vencimento, setVencimento] = useState<string | null>(null);
  const [vencParsed, setVencParsed] = useState<ParsedDate | null>({ ok: false, reason: "empty" });
  const [contato, setContato] = useState("");
  const [arquivos, setArquivos] = useState<UploadItem[]>([]);
  const [termos, setTermos] = useState(false);

  const [submitErrors, setSubmitErrors] = useState<FormError[]>([]);
  const [fieldErrors, setFieldErrors] = useState<Record<string, string | undefined>>({});
  const [submitCount, setSubmitCount] = useState(0);

  const validar = (): FormError[] => {
    const e: FormError[] = [];
    const digits = cpf.replace(/\D/g, "");
    if (!digits) e.push({ target: "cpf", message: "Informe o CPF" });
    else if (digits.length !== 11) e.push({ target: "cpf", message: "O CPF deve ter 11 dígitos" });
    if (!banco) e.push({ target: "banco", message: "Escolha o banco" });
    const venc = mensagemDeData(vencParsed, "a data de vencimento");
    if (venc) e.push({ target: "vencimento", message: venc });
    else if (vencimento && vencimento < hojeIso) e.push({ target: "vencimento", message: "A data de vencimento deve ser hoje ou depois" });
    if (!contato) e.push({ target: "contato", message: "Escolha uma forma de contato" });
    if (!arquivos.some((a) => a.status !== "error")) e.push({ target: "contrato", message: "Envie ao menos um documento da empresa" });
    if (!termos) e.push({ target: "termos", message: "Aceite os termos para continuar" });
    return e;
  };

  const onSubmit = (ev: FormEvent) => {
    ev.preventDefault();
    const found = validar();
    setSubmitErrors(found);
    setFieldErrors(Object.fromEntries(found.map((x) => [x.target, x.message])));
    setSubmitCount((n) => n + 1);
    if (found.length === 0) toast.show({ message: "Cadastro enviado", tone: "success" });
  };

  return (
    <form noValidate onSubmit={onSubmit} className="flex max-w-form flex-col gap-6">
      <ErrorSummary errors={submitErrors} submitCount={submitCount} />
      <FormField id="cpf" label="CPF" hint="Só números, 11 dígitos" required error={fieldErrors.cpf}>
        <Input inputMode="numeric" autoComplete="off" value={cpf} onChange={(e) => setCpf(e.target.value)} />
      </FormField>
      <Combobox
        id="banco" label="Banco" hint="Digite o nome ou o código" required
        options={bancos} value={banco} onChange={setBanco} error={fieldErrors.banco}
      />
      <FormField id="vencimento" label="Data de vencimento" hint="dd/mm/aaaa, por exemplo 25/12/2026" required error={fieldErrors.vencimento}>
        <DateField
          value={vencimento}
          calendar
          min={hojeIso}
          onChange={(iso, parsed) => { setVencimento(iso); setVencParsed(parsed); }}
          onBlur={() => setFieldErrors((e) => ({ ...e, vencimento: mensagemDeData(vencParsed, "a data de vencimento") }))}
        />
      </FormField>
      <Fieldset id="contato" legend="Forma de contato" required error={fieldErrors.contato}>
        <Radio name="contato" value="email" label="E-mail" checked={contato === "email"} onChange={() => setContato("email")} invalid={!!fieldErrors.contato} />
        <Radio name="contato" value="telefone" label="Telefone" checked={contato === "telefone"} onChange={() => setContato("telefone")} invalid={!!fieldErrors.contato} />
      </Fieldset>
      <FileUpload
        id="contrato"
        label="Documentos da empresa"
        hint="PDF ou JPG, até 10 MB cada, no máximo 3 arquivos"
        required
        multiple
        maxFiles={3}
        accept={[".pdf", ".jpg", ".jpeg"]}
        acceptLabel="PDF ou JPG"
        maxSize={10 * 1024 * 1024}
        items={arquivos}
        onAdd={(novos) => setArquivos((a) => [...a, ...novos])}
        onRemove={(id) => setArquivos((a) => a.filter((x) => x.id !== id))}
        error={fieldErrors.contrato}
      />
      <Fieldset id="termos" legend="Termos" error={fieldErrors.termos}>
        <Checkbox label="Li e aceito os termos de uso" checked={termos} onChange={(e) => setTermos(e.target.checked)} invalid={!!fieldErrors.termos} />
      </Fieldset>
      <Row>
        <Button type="submit" variant="primary">Enviar cadastro</Button>
      </Row>
    </form>
  );
}

export function FormsPage() {
  const [itens, setItens] = useState({ a: true, b: false, c: false });
  const all = itens.a && itens.b && itens.c;
  const some = (itens.a || itens.b || itens.c) && !all;
  const [notif, setNotif] = useState(true);
  const [busy, setBusy] = useState(false);
  const [plano, setPlano] = useState("mensal");
  const [unico, setUnico] = useState<UploadItem[]>([]);
  const [nascimento, setNascimento] = useState<string | null>(null);

  return (
    <>
      <PageHeader title="Formulários" description="Campos, grupos, validação e resumo de erros." />

      <Section heading="Formulário com validação" description="Envie vazio: o resumo recebe o foco e cada link leva ao campo. Com um erro só, o foco vai direto ao campo.">
        <CadastroForm />
      </Section>

      <Section heading="Campos de texto">
        <Demo title="Input e Textarea">
          <div className="grid gap-6 md:grid-cols-2">
            <FormField label="Nome completo" hint="Como está no documento">
              <Input autoComplete="name" />
            </FormField>
            <FormField label="Busca">
              <Input type="search" prefix={<Search />} placeholder="Buscar faturas…" />
            </FormField>
            <FormField label="Valor">
              <Input inputMode="decimal" prefix="R$" suffix="por mês" defaultValue="1.200,00" />
            </FormField>
            <FormField label="E-mail" error="Digite um e-mail no formato nome@exemplo.com">
              <Input type="email" defaultValue="maria@" />
            </FormField>
            <FormField label="Código do cliente" hint="Gerado automaticamente">
              <Input disabled defaultValue="CL-2026-0042" />
            </FormField>
            <FormField label="Observações" required>
              <Textarea rows={3} />
            </FormField>
          </div>
        </Demo>
        <Demo title="Select">
          <div className="grid gap-6 md:grid-cols-2">
            <FormField label="Estado">
              <Select>
                <option value="SP">São Paulo</option>
                <option value="RJ">Rio de Janeiro</option>
                <option value="MG">Minas Gerais</option>
              </Select>
            </FormField>
            <FormField label="Itens por página">
              <Select placeholder={null} defaultValue="25" size="sm">
                <option>10</option><option>25</option><option>50</option>
              </Select>
            </FormField>
          </div>
        </Demo>
        <Demo title="DateField sem calendário" note="Aceita 25121990, 25-12-1990 ou colar. Formata ao sair do campo.">
          <FormField label="Data de nascimento" hint="dd/mm/aaaa">
            <DateField value={nascimento} autoComplete="bday" onChange={(iso) => setNascimento(iso)} />
          </FormField>
          <p className="text-sm text-fg-secondary">Valor ISO: <span className="font-mono">{nascimento ?? "null"}</span></p>
        </Demo>
      </Section>

      <Section heading="Escolhas">
        <Demo title="Checkbox com estado misto">
          <Fieldset legend="Relatórios">
            <Checkbox
              label="Todos"
              checked={all}
              indeterminate={some}
              onChange={(e) => setItens({ a: e.target.checked, b: e.target.checked, c: e.target.checked })}
            />
            <div className="flex flex-col gap-2 pl-6">
              <Checkbox label="Vendas" checked={itens.a} onChange={(e) => setItens((s) => ({ ...s, a: e.target.checked }))} />
              <Checkbox label="Estoque" description="Atualizado diariamente às 6h" checked={itens.b} onChange={(e) => setItens((s) => ({ ...s, b: e.target.checked }))} />
              <Checkbox label="Financeiro (sem permissão)" disabled checked={itens.c} onChange={() => {}} />
            </div>
          </Fieldset>
        </Demo>
        <Demo title="RadioCard">
          <Fieldset legend="Plano">
            <div className="grid gap-3 md:grid-cols-2">
              <RadioCard name="plano" value="mensal" label="Mensal" description="R$ 49 por mês" checked={plano === "mensal"} onChange={() => setPlano("mensal")} />
              <RadioCard name="plano" value="anual" label="Anual" description="R$ 490 por ano, 2 meses grátis" checked={plano === "anual"} onChange={() => setPlano("anual")} />
            </div>
          </Fieldset>
        </Demo>
        <Demo title="Switch" note="Efeito imediato. Ocupado enquanto salva; erro de salvamento ao lado.">
          <Switch
            label="Notificações por e-mail"
            description="Resumo semanal das faturas"
            checked={notif}
            busy={busy}
            onChange={(e) => {
              const next = e.target.checked;
              setBusy(true);
              window.setTimeout(() => { setNotif(next); setBusy(false); }, 1200);
            }}
          />
          <Switch label="Modo de manutenção" checked={false} onChange={() => {}} error="Não foi possível salvar. Tente de novo." />
          <Switch label="Recurso indisponível" disabled checked={false} onChange={() => {}} />
        </Demo>
        <Demo title="FileUpload de um arquivo" note="No modo de um arquivo, escolher outro substitui o anterior.">
          <FileUpload
            label="Foto do documento"
            hint="JPG ou PNG, até 2 MB"
            accept={[".jpg", ".jpeg", ".png"]}
            acceptLabel="JPG ou PNG"
            maxSize={2 * 1024 * 1024}
            items={unico}
            onAdd={(novos) => setUnico((a) => [...a, ...novos])}
            onRemove={(id) => setUnico((a) => a.filter((x) => x.id !== id))}
          />
        </Demo>
      </Section>
    </>
  );
}
