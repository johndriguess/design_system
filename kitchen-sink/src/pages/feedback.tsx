import { useEffect, useState } from "react";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Alert } from "../ds/alert";
import { Badge } from "../ds/badge";
import { Button } from "../ds/button";
import { useToast } from "../ds/toast";
import { useAnnounce } from "../ds/announcer";
import { Loadable, Skeleton, SkeletonText, Spinner } from "../ds/loading";
import { ProgressBar } from "../ds/progress-bar";
import { EmptyState } from "../ds/empty-state";
import { Card } from "../ds/card";
import { Demo, Row } from "../demo";

export function FeedbackPage() {
  const toast = useToast();
  const announce = useAnnounce();
  const [dismissed, setDismissed] = useState(false);
  const [loading, setLoading] = useState(false);
  const [progress, setProgress] = useState(0);
  const [running, setRunning] = useState(false);

  useEffect(() => {
    if (!running) return;
    const id = window.setInterval(() => {
      setProgress((p) => {
        if (p >= 120) { setRunning(false); return p; }
        return p + 8;
      });
    }, 400);
    return () => window.clearInterval(id);
  }, [running]);

  const reload = () => {
    setLoading(true);
    window.setTimeout(() => setLoading(false), 2000);
  };

  return (
    <>
      <PageHeader title="Feedback" description="Alert, Badge, Toast, anúncios, carregamento, progresso e estado vazio." />

      <Section heading="Alert">
        <Demo title="Tons">
          <Alert tone="info" title="Manutenção programada">O sistema fica indisponível no domingo, das 2h às 4h.</Alert>
          <Alert tone="success">Pagamento confirmado. O recibo foi enviado por e-mail.</Alert>
          <Alert tone="warning" title="Certificado vence em 7 dias" actions={<Button size="sm">Renovar certificado</Button>}>
            Sem o certificado, a emissão de notas para.
          </Alert>
          <Alert tone="danger" title="Não foi possível emitir a nota">A Receita não respondeu. Tente de novo em alguns minutos.</Alert>
          {!dismissed ? (
            <Alert tone="info" onDismiss={() => setDismissed(true)}>Este aviso pode ser fechado.</Alert>
          ) : (
            <Row><Button size="sm" onClick={() => setDismissed(false)}>Mostrar o aviso de novo</Button></Row>
          )}
        </Demo>
      </Section>

      <Section heading="Badge">
        <Demo title="Tons e contagem" note="Fundo sólido com texto preto ou branco, sem ícone: o texto diz o status sozinho. A contagem tem rótulo para o leitor.">
          <Row>
            <Badge>Rascunho</Badge>
            <Badge tone="info">Em análise</Badge>
            <Badge tone="success">Paga</Badge>
            <Badge tone="warning">Vence hoje</Badge>
            <Badge tone="danger">Atrasada</Badge>
            <Badge count={12} countLabel="12 notificações não lidas" />
            <Badge count={150} countLabel="150 mensagens" />
          </Row>
        </Demo>
      </Section>

      <Section heading="Toast e anúncios">
        <Demo title="Toast" note="No máximo 3 na pilha. Só informativos e de sucesso sem ação somem sozinhos (6s, pausa com foco ou hover). F8 leva o foco aos toasts.">
          <Row>
            <Button onClick={() => toast.show({ message: "Rascunho salvo" })}>Informativo</Button>
            <Button onClick={() => toast.show({ message: "Fatura enviada ao cliente", tone: "success" })}>Sucesso</Button>
            <Button onClick={() => toast.show({ message: "A exportação demorou mais que o normal", tone: "warning" })}>Atenção</Button>
            <Button onClick={() => toast.show({ message: "Não foi possível excluir a fatura", tone: "danger" })}>Erro</Button>
            <Button
              onClick={() => toast.show({
                message: "Fatura arquivada",
                action: { label: "Desfazer", onAction: () => toast.show({ message: "Fatura restaurada", tone: "success" }) },
              })}
            >
              Com ação
            </Button>
          </Row>
        </Demo>
        <Demo title="Anúncio sem mudança visual" note="announce() fala na região de status. Repetir a mesma mensagem é lido de novo.">
          <Row>
            <Button onClick={() => announce("3 resultados encontrados")}>Anunciar (educado)</Button>
            <Button onClick={() => announce("Conexão perdida", { politeness: "assertive" })}>Anunciar (assertivo)</Button>
          </Row>
        </Demo>
      </Section>

      <Section heading="Carregamento e progresso">
        <Demo title="Spinner e Skeleton">
          <Row>
            <Spinner label="Carregando faturas…" />
            <Spinner label="Carregando" size="md" hideLabel />
          </Row>
          <div className="flex max-w-reading flex-col gap-3">
            <Skeleton shape="circle" className="size-12" />
            <Skeleton shape="line" className="w-1/2" />
            <SkeletonText lines={3} />
          </div>
        </Demo>
        <Demo title="Loadable" note="O substituto só aparece após 300ms. Ao recarregar, o conteúdo anterior continua visível.">
          <Row><Button onClick={reload}>Recarregar</Button></Row>
          <Loadable loading={loading} label="Carregando resumo…" fallback={<SkeletonText lines={2} />}>
            <p className="text-sm text-fg">Resumo do mês: 42 faturas emitidas, 38 pagas.</p>
          </Loadable>
        </Demo>
        <Demo title="ProgressBar">
          <ProgressBar label="Importando clientes" value={Math.min(progress, 120)} max={120} valueText={`${Math.min(progress, 120)} de 120`} />
          <ProgressBar label="Espaço usado" value={72} />
          <Row>
            <Button onClick={() => { setProgress(0); setRunning(true); }} disabled={running}>Iniciar importação</Button>
          </Row>
        </Demo>
      </Section>

      <Section heading="Estado vazio e Card">
        <Demo title="EmptyState">
          <EmptyState
            title="Nenhuma fatura ainda"
            description="As faturas emitidas aparecem aqui."
            actions={<Button variant="primary">Emitir fatura</Button>}
          />
        </Demo>
        <Demo title="Card">
          <div className="grid gap-4 md:grid-cols-2">
            <Card title="Plano atual" description="Mensal, renova em 12/01/2027" actions={<Button size="sm">Alterar</Button>}>
              <p className="text-sm text-fg">R$ 49 por mês</p>
            </Card>
            <Card href="#/dados" title="Relatórios" description="Faturamento, inadimplência e clientes." />
          </div>
        </Demo>
      </Section>
    </>
  );
}
