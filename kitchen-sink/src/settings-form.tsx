import { FormField } from "./ds/form-field";
import { Select } from "./ds/select";
import { Switch } from "./ds/switch";
import { useSettings, type Settings } from "./settings";

/** Controles de tema, marca, densidade, fundos e espaçamento. Também aparecem na página Auditoria. */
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
      <FormField label="Fundos" hint="Em avaliação. Camadas: página mais escura que os cards. Tom: neutros com a cor da marca.">
        <Select placeholder={null} value={settings.surfaces} onChange={(e) => update({ surfaces: e.target.value as Settings["surfaces"] })}>
          <option value="current">Atual (canvas L 0.985)</option>
          <option value="layers">Camadas (canvas L 0.960)</option>
          <option value="tinted">Camadas + tom de marca</option>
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
