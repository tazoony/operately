import React from "react";
import { useTranslation } from "react-i18next";

import { PrimaryButton, SecondaryButton } from "../Button";
import { DivLink } from "../Link";
import { SidebarSection } from "../SidebarSection";
import classNames from "../utils/classnames";
import type {
  PluginBadge,
  PluginBlock,
  PluginCommand,
  PluginLink,
  PluginSection,
  PluginSlotProps,
  PluginText,
  PluginTextField,
} from "./types";

export type {
  PluginBadge,
  PluginBadgeTone,
  PluginBlock,
  PluginCommand,
  PluginLink,
  PluginSection,
  PluginSlotProps,
  PluginText,
  PluginTextField,
} from "./types";

export function PluginSlot({ contributions, onRunCommand, testId }: PluginSlotProps) {
  if (!contributions || contributions.length === 0) return null;

  return (
    <div className="space-y-6" data-test-id={testId ?? "plugin-slot"}>
      {contributions.map((block, index) => (
        <PluginBlockView key={blockKey(block, index)} block={block} onRunCommand={onRunCommand} />
      ))}
    </div>
  );
}

export function PluginLinks({ links, className, testId }: { links: PluginLink[]; className?: string; testId?: string }) {
  if (!links || links.length === 0) return null;

  return (
    <div className={classNames("flex items-center gap-1 lg:gap-2.5", className)} data-test-id={testId}>
      {links.map((link) => (
        <DivLink
          key={`${link.url}-${link.label}`}
          to={link.url}
          className="font-semibold flex items-center gap-1 cursor-pointer group hover:bg-surface-base px-1.5 py-0.5 rounded whitespace-nowrap"
        >
          {link.label}
          {link.badge ? <BadgeView badge={link.badge} /> : null}
        </DivLink>
      ))}
    </div>
  );
}

function PluginBlockView({
  block,
  onRunCommand,
}: {
  block: PluginBlock;
  onRunCommand?: PluginSlotProps["onRunCommand"];
}) {
  switch (block.type) {
    case "section":
      return <SectionView section={block} onRunCommand={onRunCommand} />;
    case "text":
      return <TextView block={block} />;
    case "link":
      return <LinkView block={block} />;
    case "badge":
      return <BadgeView badge={block} />;
    case "command":
      return <CommandView command={block} onRunCommand={onRunCommand} />;
    default:
      return null;
  }
}

function SectionView({
  section,
  onRunCommand,
}: {
  section: PluginSection;
  onRunCommand?: PluginSlotProps["onRunCommand"];
}) {
  const items = section.items ?? [];
  const commands = section.commands ?? [];

  return (
    <SidebarSection title={section.title} testId={`plugin-section-${section.id}`}>
      {section.error ? (
        <div className="text-sm text-content-error" data-test-id={`plugin-section-error-${section.id}`}>
          {section.error}
        </div>
      ) : items.length === 0 ? (
        <div className="text-sm text-content-dimmed">{section.empty}</div>
      ) : (
        <div className="space-y-2">
          {items.map((item, index) => (
            <PluginBlockView key={blockKey(item, index)} block={item} onRunCommand={onRunCommand} />
          ))}
        </div>
      )}

      {commands.length > 0 && (
        <div className="mt-3 space-y-2">
          {commands.map((command) => (
            <CommandView key={command.id} command={command} onRunCommand={onRunCommand} />
          ))}
        </div>
      )}
    </SidebarSection>
  );
}

function TextView({ block }: { block: PluginText }) {
  return <div className="text-sm text-content-base">{block.content}</div>;
}

function LinkView({ block }: { block: PluginLink }) {
  return (
    <div className="flex items-center gap-2 text-sm">
      <DivLink to={block.url} className="text-link-base hover:underline">
        {block.label}
      </DivLink>
      {block.badge ? <BadgeView badge={block.badge} /> : null}
    </div>
  );
}

function BadgeView({ badge }: { badge: PluginBadge }) {
  return (
    <span
      className={classNames(
        "inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-medium border",
        badgeToneClass(badge.tone),
      )}
      data-test-id="plugin-badge"
    >
      {badge.label}
    </span>
  );
}

function CommandView({
  command,
  onRunCommand,
}: {
  command: PluginCommand;
  onRunCommand?: PluginSlotProps["onRunCommand"];
}) {
  const { t } = useTranslation();
  const [open, setOpen] = React.useState(false);
  const [values, setValues] = React.useState<Record<string, string>>({});
  const [submitting, setSubmitting] = React.useState(false);
  const fields = command.form ?? [];

  const submit = async () => {
    if (!onRunCommand) return;
    setSubmitting(true);
    try {
      await onRunCommand(command.id, values);
      setOpen(false);
      setValues({});
    } finally {
      setSubmitting(false);
    }
  };

  if (!open) {
    return (
      <SecondaryButton size="xs" onClick={() => setOpen(true)} testId={`plugin-command-${command.id}`}>
        {command.label}
      </SecondaryButton>
    );
  }

  return (
    <div className="rounded border border-stroke-base p-3 space-y-2" data-test-id={`plugin-command-form-${command.id}`}>
      {fields.map((field) => (
        <TextFieldInput
          key={field.name}
          field={field}
          value={values[field.name] ?? ""}
          onChange={(value) => setValues((current) => ({ ...current, [field.name]: value }))}
        />
      ))}
      <div className="flex items-center gap-2">
        <PrimaryButton size="xs" onClick={submit} loading={submitting} testId={`plugin-command-submit-${command.id}`}>
          {command.label}
        </PrimaryButton>
        <SecondaryButton size="xs" onClick={() => setOpen(false)} disabled={submitting}>
          {t("Cancel")}
        </SecondaryButton>
      </div>
    </div>
  );
}

function TextFieldInput({
  field,
  value,
  onChange,
}: {
  field: PluginTextField;
  value: string;
  onChange: (value: string) => void;
}) {
  return (
    <label className="block space-y-1 text-sm">
      <span className="font-medium">{field.label}</span>
      <input
        type="text"
        className="w-full rounded border border-stroke-base bg-surface-base px-2 py-1"
        value={value}
        placeholder={field.placeholder ?? undefined}
        required={field.required !== false}
        onChange={(event) => onChange(event.target.value)}
        data-test-id={`plugin-field-${field.name}`}
      />
    </label>
  );
}

function blockKey(block: PluginBlock, index: number) {
  if ("id" in block && block.id) return block.id;
  if ("label" in block && block.label) return `${block.type}-${block.label}-${index}`;
  return `${block.type}-${index}`;
}

function badgeToneClass(tone: PluginBadge["tone"]) {
  switch (tone) {
    case "success":
      return "bg-callout-success-bg text-callout-success-content border-callout-success-border";
    case "warning":
      return "bg-callout-warning-bg text-callout-warning-content border-callout-warning-border";
    case "critical":
      return "bg-callout-error-bg text-callout-error-content border-callout-error-border";
    case "info":
      return "bg-callout-info-bg text-callout-info-content border-callout-info-border";
    default:
      return "bg-surface-dimmed text-content-dimmed border-stroke-base";
  }
}
