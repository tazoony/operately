import { useQuery } from "@tanstack/react-query";
import type { PluginBlock } from "turboui";

import Api from "@/api";

export function usePluginProjectTabs(projectId?: string | null) {
  const { data } = useQuery({
    ...Api.plugins.contributionsQueryOptions({
      slot: "tabs:project",
      resourceId: projectId ?? undefined,
    }),
    enabled: Boolean(projectId),
  });

  const contributions = (data?.contributions as PluginBlock[] | undefined) ?? [];

  return contributions
    .filter((block): block is Extract<PluginBlock, { type: "link" }> => block.type === "link")
    .map((link, index) => ({
      id: `plugin-${index}-${link.label}`,
      label: link.label,
      href: link.url,
    }));
}
