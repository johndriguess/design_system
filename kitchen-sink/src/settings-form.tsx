import { FormField } from "./ds/form-field";
import { Select } from "./ds/select";
import { Switch } from "./ds/switch";
import { useSettings, type Settings } from "./settings";

/** Controles de tema, marca, densidade e espaçamento. Também aparecem na página Auditoria. */
export function SettingsForm() {
  const { settings, update } = useSettings();
  return (
    <div className="flex flex-col gap-4">
      <FormField label="Tema">
        <Select placeholder={null} value={settings.theme} onChange={(e) => update({ theme: e.target.value as Settings["theme"] })}>
          <option value="light">Claro</option>
          <option value="dark">Escuro</option>
        </Select>
      </FormField>
      <FormField label="Marca" hint="A marca B troca matiz, neutros, raios e fonte de título (brand-b.css).">
        <Select placeholder={null} value={settings.brand} onChange={(e) => update({ brand: e.target.value as Settings["brand"] })}>
          <option value="padrao">Padrão</option>
          <option value="b">Marca B (demonstração)</option>
        </Select>
      </FormField>
      <FormField label="Densidade">
        <Select placeholder={null} value={settings.density} onChange={(e) => update({ density: e.target.value as Settings["density"] })}>
          <option value="comfortable">Confortável</option>
          <option value="compact">Compacta</option>
        </Select>
      </FormField>
      <FormField label="Fonte" hint="Em avaliação. Todas abertas (OFL) e servidas localmente.">
        <Select placeholder={null} value={settings.font} onChange={(e) => update({ font: e.target.value as Settings["font"] })}>
          <option value="system">Sistema (atual)</option>
          <option value="public">Public Sans</option>
          <option value="plex">IBM Plex Sans</option>
          <option value="atkinson">Atkinson Hyperlegible Next</option>
        </Select>
      </FormField>
      <FormField label="Espaçamento nos títulos" hint="Em avaliação. Títulos são text-2xl e maiores.">
        <Select placeholder={null} value={settings.headingTracking} onChange={(e) => update({ headingTracking: e.target.value as Settings["headingTracking"] })}>
          <option value="open">Aberto, 0.06em (atual)</option>
          <option value="0">Zero</option>
        </Select>
      </FormField>
      <Switch
        label="Cabeçalho em faixa"
        description="Em avaliação. Título da página sobre bg-surface, com borda inferior."
        checked={settings.headerBand}
        onChange={(e) => update({ headerBand: e.target.checked })}
      />
      <Switch
        label="Espaçamento de texto do usuário"
        description="Entrelinha 1.5, parágrafo 2em, letras 0.12em, palavras 0.16em (NBR 5.1.7)."
        checked={settings.textSpacing}
        onChange={(e) => update({ textSpacing: e.target.checked })}
      />
    </div>
  );
}
