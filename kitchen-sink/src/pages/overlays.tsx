import { useState } from "react";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { AlertDialog, Dialog, Drawer } from "../ds/dialog";
import { Button } from "../ds/button";
import { FormField } from "../ds/form-field";
import { Input } from "../ds/input";
import { Select } from "../ds/select";
import { Combobox } from "../ds/combobox";
import { useToast } from "../ds/toast";
import { SessionTimeoutDialog, useSessionTimeout } from "../ds/session-timeout";
import { Demo, Row } from "../demo";

/** Sessão simulada: expira em 64s e avisa com 62s restantes, para cruzar o marco de 60s logo. */
function SimulatedSession({ onDone }: { onDone: (msg: string) => void }) {
  const [expiresAt, setExpiresAt] = useState(() => Date.now() + 64_000);
  const { remainingMs, warning } = useSessionTimeout({
    expiresAt,
    warnBefore: 62_000,
    onExpire: () => onDone("Sessão encerrada (simulação). O rascunho seria salvo aqui."),
  });
  return (
    <SessionTimeoutDialog
      open={warning}
      remainingMs={remainingMs}
      onExtend={() => { setExpiresAt(Date.now() + 64_000); onDone("Sessão renovada"); }}
      onSignOut={() => onDone("Você saiu (simulação)")}
    />
  );
}

export function OverlaysPage() {
  const toast = useToast();
  const [dialog, setDialog] = useState(false);
  const [alert, setAlert] = useState(false);
  const [confirming, setConfirming] = useState(false);
  const [drawer, setDrawer] = useState(false);
  const [session, setSession] = useState(false);
  const [stackDialog, setStackDialog] = useState(false);
  const [cidade, setCidade] = useState<string | null>(null);

  const endSession = (msg: string) => { setSession(false); toast.show({ message: msg }); };

  return (
    <>
      <PageHeader
        title="Sobreposições"
        description="Dialog, AlertDialog, Drawer e o aviso de sessão. O foco entra, fica preso e volta ao gatilho ao fechar."
      />

      <Section heading="Dialog e AlertDialog">
        <Demo title="Dialog com formulário">
          <Row><Button onClick={() => setDialog(true)}>Editar cliente</Button></Row>
          <Dialog
            open={dialog}
            onOpenChange={setDialog}
            title="Editar cliente"
            description="As alterações valem para as próximas faturas."
            footer={(close) => (
              <>
                <Button variant="primary" onClick={() => { close(); toast.show({ message: "Cliente atualizado", tone: "success" }); }}>Salvar</Button>
                <Button variant="ghost" onClick={close}>Cancelar</Button>
              </>
            )}
          >
            <div className="flex flex-col gap-4">
              <FormField label="Razão social"><Input defaultValue="Padaria Estrela Ltda." /></FormField>
              <FormField label="Regime tributário">
                <Select placeholder={null} defaultValue="simples">
                  <option value="simples">Simples Nacional</option>
                  <option value="presumido">Lucro presumido</option>
                </Select>
              </FormField>
              <Combobox
                label="Cidade" options={[
                  { id: "sp", label: "São Paulo" }, { id: "rj", label: "Rio de Janeiro" },
                  { id: "bh", label: "Belo Horizonte" }, { id: "rec", label: "Recife" },
                ]}
                value={cidade} onChange={setCidade}
              />
            </div>
          </Dialog>
        </Demo>
        <Demo title="AlertDialog destrutivo" note="Foco inicial em Cancelar. Clique fora não fecha. O botão destrutivo fica ocupado enquanto a ação roda.">
          <Row><Button variant="danger" onClick={() => setAlert(true)}>Excluir projeto</Button></Row>
          <AlertDialog
            open={alert}
            onOpenChange={setAlert}
            title="Excluir o projeto Aurora?"
            description="As 42 faturas do projeto também serão excluídas. Isso não pode ser desfeito."
            confirmLabel="Excluir projeto"
            confirming={confirming}
            onConfirm={async () => {
              setConfirming(true);
              await new Promise((r) => setTimeout(r, 1500));
              setConfirming(false);
              setAlert(false);
              toast.show({ message: "Projeto excluído", tone: "success" });
            }}
          />
        </Demo>
        <Demo title="Drawer">
          <Row><Button onClick={() => setDrawer(true)}>Filtros</Button></Row>
          <Drawer
            open={drawer}
            onOpenChange={setDrawer}
            title="Filtros"
            footer={(close) => <Button variant="primary" onClick={close}>Aplicar filtros</Button>}
          >
            <div className="flex flex-col gap-4">
              <FormField label="Status">
                <Select>
                  <option>Paga</option><option>Em aberto</option><option>Atrasada</option>
                </Select>
              </FormField>
              <FormField label="Cliente"><Input /></FormField>
            </div>
          </Drawer>
        </Demo>
      </Section>

      <Section heading="Aviso de sessão">
        <Demo
          title="SessionTimeoutDialog"
          note="Simulação: o aviso abre em 2 segundos, anuncia o marco de 60s logo depois e o de 15s perto do fim. Esc ou Continuar conectado renovam."
        >
          <Row>
            <Button onClick={() => setSession(true)} disabled={session}>Simular sessão expirando</Button>
            <Button onClick={() => { setStackDialog(true); setSession(true); }} disabled={session}>
              Simular sobre um Dialog aberto
            </Button>
          </Row>
          {session && <SimulatedSession onDone={endSession} />}
          <Dialog
            open={stackDialog}
            onOpenChange={setStackDialog}
            title="Nova fatura"
            description="O aviso de sessão vai abrir por cima deste dialog. Ao fechar o aviso, o foco volta para cá."
            footer={(close) => <Button variant="primary" onClick={close}>Fechar</Button>}
          >
            <FormField label="Descrição do serviço"><Input /></FormField>
          </Dialog>
        </Demo>
      </Section>
    </>
  );
}
