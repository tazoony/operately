export type PluginBadgeTone = "neutral" | "info" | "success" | "warning" | "critical";

export interface PluginBadge {
  type: "badge";
  label: string;
  tone: PluginBadgeTone;
}

export interface PluginText {
  type: "text";
  content: string;
}

export interface PluginLink {
  type: "link";
  label: string;
  url: string;
  badge?: PluginBadge | null;
}

export interface PluginTextField {
  type: "text_field";
  name: string;
  label: string;
  placeholder?: string | null;
  required?: boolean;
}

export interface PluginCommand {
  type: "command";
  id: string;
  label: string;
  form?: PluginTextField[];
}

export interface PluginSection {
  type: "section";
  id: string;
  title: string;
  empty?: string | null;
  error?: string | null;
  items?: Array<PluginText | PluginLink | PluginBadge>;
  commands?: PluginCommand[];
}

export type PluginBlock = PluginSection | PluginText | PluginLink | PluginBadge | PluginCommand;

export interface PluginSlotProps {
  contributions: PluginBlock[];
  pluginId?: string;
  onRunCommand?: (commandId: string, params: Record<string, string>) => Promise<void>;
  testId?: string;
}
