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
      <FormField label="Espaçamento de letras" hint="Identidade da marca, em avaliação.">
        <Select placeholder={null} value={settings.tracking} onChange={(e) => update({ tracking: e.target.value as Settings["tracking"] })}>
          <option value="none">Nenhum (atual)</option>
          <option value="graded">Por tamanho: pequeno +0.05em, corpo +0.015em, títulos 0</option>
          <option value="half">50% do teste: letras +0.06em (inclui títulos), palavras +0.08em</option>
        </Select>
      </FormField>
      <Switch
        label="Espaçamento de texto do usuário"
        description="Entrelinha 1.5, parágrafo 2em, letras 0.12em, palavras 0.16em (NBR 5.1.7)."
        checked={settings.textSpacing}
        onChange={(e) => update({ textSpacing: e.target.checked })}
      />
    </div>
  );
}
