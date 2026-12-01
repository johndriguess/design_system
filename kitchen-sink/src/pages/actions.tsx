import { useState } from "react";
import { Bold, Copy, Download, Pencil, Plus, Trash2 } from "lucide-react";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Button, ButtonLink, IconButton, type ButtonVariant } from "../ds/button";
import { Tooltip } from "../ds/tooltip";
import { DropdownMenu, MenuItem, MenuSection, MenuSeparator } from "../ds/dropdown-menu";
import { Popover } from "../ds/popover";
import { FormField } from "../ds/form-field";
import { Input } from "../ds/input";
import { useToast } from "../ds/toast";
import { Demo, Row } from "../demo";

const variants: ButtonVariant[] = ["primary", "secondary", "ghost", "danger"];
const labels: Record<ButtonVariant, string> = { primary: "Salvar", secondary: "Cancelar", ghost: "Ver detalhes", danger: "Excluir" };

export function ActionsPage() {
  const [saving, setSaving] = useState(false);
  const [bold, setBold] = useState(false);
  const toast = useToast();

  const save = () => {
    setSaving(true);
    window.setTimeout(() => setSaving(false), 2500);
  };

  return (
    <>
      <PageHeader title="Ações" description="Button, IconButton, ButtonLink, Tooltip, DropdownMenu e Popover." />

      <Section heading="Button">
        <Demo title="Variantes e tamanhos">
          {(["sm", "md", "lg"] as const).map((size) => (
            <Row key={size}>
              {variants.map((v) => (
                <Button key={v} variant={v} size={size}>
                  {labels[v]} ({size})
                </Button>
              ))}
            </Row>
          ))}
        </Demo>
        <Demo title="Com ícone, largura total e inativo">
          <Row>
            <Button variant="primary" iconStart={<Plus />}>Nova fatura</Button>
            <Button iconEnd={<Download />}>Exportar CSV</Button>
            <Button disabled>Inativo</Button>
            <Button variant="primary" disabled>Inativo</Button>
          </Row>
          <Button variant="secondary" fullWidth>Largura total</Button>
        </Demo>
        <Demo title="Carregando" note="O botão mantém a largura, fica ocupado e anuncia o loadingText.">
          <Row>
            <Button variant="primary" loading={saving} loadingText="Salvando alterações…" onClick={save}>
              Salvar alterações
            </Button>
          </Row>
        </Demo>
      </Section>

      <Section heading="IconButton e ButtonLink">
        <Demo title="IconButton" note="O nome acessível também aparece como tooltip (hover ou foco).">
          <Row>
            <IconButton label="Editar" icon={<Pencil />} />
            <IconButton label="Copiar" icon={<Copy />} variant="secondary" />
            <IconButton label="Excluir" icon={<Trash2 />} variant="danger" />
            <IconButton label="Negrito" icon={<Bold />} pressed={bold} onClick={() => setBold((b) => !b)} />
            <IconButton label="Editar (pequeno)" icon={<Pencil />} size="sm" />
          </Row>
        </Demo>
        <Demo title="ButtonLink">
          <Row>
            <ButtonLink href="#/formularios" variant="primary">Ir para formulários</ButtonLink>
            <ButtonLink href="https://www.abnt.org.br/" external>Site da ABNT</ButtonLink>
          </Row>
        </Demo>
      </Section>

      <Section heading="Tooltip">
        <Demo title="Tooltip complementar" note="O conteúdo complementa o nome: vira descrição (aria-describedby). Esc fecha.">
          <Row>
            <Tooltip content="Disponível em 1 a 2 dias úteis">
              <Button>Solicitar segunda via</Button>
            </Tooltip>
          </Row>
        </Demo>
      </Section>

      <Section heading="DropdownMenu">
        <Demo title="Gatilho com texto e só ícone" note="O primeiro menu tem seções (MenuSection), item inativo e item destrutivo.">
          <Row>
            <DropdownMenu label="Ações" onAction={(id) => toast.show({ message: `Ação: ${id}` })}>
              <MenuSection aria-label="Edição">
                <MenuItem id="editar" icon={<Pencil />}>Editar</MenuItem>
                <MenuItem id="duplicar" icon={<Copy />}>Duplicar</MenuItem>
                <MenuItem id="indisponivel" isDisabled>Arquivar (indisponível)</MenuItem>
              </MenuSection>
              <MenuSeparator />
              <MenuSection aria-label="Ações destrutivas">
                <MenuItem id="excluir" icon={<Trash2 />} tone="danger">Excluir</MenuItem>
              </MenuSection>
            </DropdownMenu>
            <DropdownMenu iconLabel="Mais ações" context="fatura 1234" placement="bottom end" onAction={(id) => toast.show({ message: `Ação: ${id}` })}>
              <MenuItem id="baixar" icon={<Download />}>Baixar PDF</MenuItem>
              <MenuItem id="excluir" icon={<Trash2 />} tone="danger">Excluir</MenuItem>
            </DropdownMenu>
          </Row>
        </Demo>
      </Section>

      <Section heading="Popover">
        <Demo title="Popover com formulário" note="O foco vai para o painel e volta ao gatilho ao fechar.">
          <Row>
            <Popover trigger="Renomear" title="Renomear projeto">
              {({ close }) => (
                <form
                  className="flex flex-col gap-4"
                  onSubmit={(e) => { e.preventDefault(); close(); toast.show({ message: "Projeto renomeado", tone: "success" }); }}
                >
                  <FormField label="Nome do projeto">
                    <Input defaultValue="Projeto Aurora" />
                  </FormField>
                  <Row>
                    <Button type="submit" variant="primary">Salvar</Button>
                    <Button type="button" variant="ghost" onClick={close}>Cancelar</Button>
                  </Row>
                </form>
              )}
            </Popover>
          </Row>
        </Demo>
      </Section>
    </>
  );
}
