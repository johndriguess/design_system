import { useRef, useState } from "react";
import { PageHeader } from "../ds/page-header";
import { Section } from "../ds/heading";
import { Breadcrumb } from "../ds/breadcrumb";
import { Pagination } from "../ds/pagination";
import { Tabs } from "../ds/tabs";
import { TagList, type TagItem } from "../ds/tag";
import { Button } from "../ds/button";
import { Demo, Row } from "../demo";

const filtrosIniciais: TagItem[] = [
  { id: "status", label: "Status: Paga" },
  { id: "cliente", label: "Cliente: Padaria Estrela" },
  { id: "periodo", label: "Período: Novembro de 2026" },
];

export function NavigationPage() {
  const [page, setPage] = useState(4);
  const [filtros, setFiltros] = useState(filtrosIniciais);
  const addFilterRef = useRef<HTMLButtonElement>(null);

  return (
    <>
      <PageHeader
        title="Navegação"
        description="Breadcrumb, Pagination, Tabs e TagList. A Sidebar e a Topbar são as desta página: recolha a navegação no rodapé dela (telas largas) ou use Menu a 320px."
        breadcrumb={
          <Breadcrumb
            items={[
              { label: "Início", href: "#/" },
              { label: "Clientes", href: "#/navegacao" },
              { label: "Padaria Estrela Ltda.", href: "#/navegacao" },
              { label: "Faturas de 2026", href: "#/navegacao" },
              { label: "Navegação" },
            ]}
          />
        }
      />

      <Section heading="Paginação e trilha" description="O Breadcrumb desta página fica no cabeçalho, acima do título (um por página).">
        <Demo title="Pagination" note="Links reais (getHref). Aqui o clique só troca a página local.">
          <Pagination
            page={page}
            pageCount={20}
            getHref={(n) => `?pagina=${n}`}
            renderLink={({ href, ...props }) => (
              <a
                href={href}
                {...props}
                onClick={(e) => {
                  e.preventDefault();
                  setPage(Number(new URLSearchParams(href.slice(href.indexOf("?"))).get("pagina")));
                }}
              />
            )}
          />
          <p className="text-sm text-fg-secondary">Página atual: {page}</p>
        </Demo>
      </Section>

      <Section heading="Tabs">
        <Demo title="Ativação automática" note="Setas trocam a aba e o painel na hora.">
          <Tabs
            aria-label="Seções do cliente"
            items={[
              { id: "resumo", label: "Resumo", content: <p className="text-sm text-fg">42 faturas, R$ 18.400 em aberto.</p> },
              { id: "faturas", label: "Faturas", content: <p className="text-sm text-fg">Lista de faturas do cliente.</p> },
              { id: "contatos", label: "Contatos", content: <p className="text-sm text-fg">Maria Souza, financeiro.</p> },
              { id: "historico", label: "Histórico de alterações", content: <p className="text-sm text-fg">Sem alterações recentes.</p> },
            ]}
          />
        </Demo>
        <Demo title="Ativação manual" note="Setas movem o foco; Enter ou Espaço ativam. Para painéis caros.">
          <Tabs
            aria-label="Relatórios"
            activation="manual"
            items={[
              { id: "vendas", label: "Vendas", content: <p className="text-sm text-fg">Relatório de vendas.</p> },
              { id: "estoque", label: "Estoque", content: <p className="text-sm text-fg">Relatório de estoque.</p> },
            ]}
          />
        </Demo>
      </Section>

      <Section heading="TagList">
        <Demo title="Filtros aplicados" note="Remover move o foco para a tag vizinha; com a lista vazia, vai para Adicionar filtro.">
          <TagList
            label="Filtros aplicados"
            items={filtros}
            onRemove={(id) => setFiltros((f) => f.filter((x) => x.id !== id))}
            onClear={() => setFiltros([])}
            focusAfterEmpty={addFilterRef}
          />
          <Row>
            <Button ref={addFilterRef} onClick={() => setFiltros(filtrosIniciais)}>Adicionar filtro</Button>
          </Row>
        </Demo>
      </Section>
    </>
  );
}
