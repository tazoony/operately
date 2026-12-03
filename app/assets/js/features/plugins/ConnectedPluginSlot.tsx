import * as React from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { PluginSlot, type PluginBlock } from "turboui";

import Api from "@/api";

interface ConnectedPluginSlotProps {
  slot: string;
  resourceId?: string;
  pluginId?: string;
  resourceType?: string;
  testId?: string;
}

export function ConnectedPluginSlot({
  slot,
  resourceId,
  pluginId = "demo",
  resourceType,
  testId,
}: ConnectedPluginSlotProps) {
  const queryClient = useQueryClient();
  const input = { slot, resourceId };

  const { data } = useQuery({
    ...Api.plugins.contributionsQueryOptions(input),
    enabled: Boolean(slot),
  });

  const runCommand = useMutation({
    ...Api.plugins.runCommandMutationOptions(),
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey: Api.plugins.contributionsQueryKey(input) });
    },
  });

  const contributions = (data?.contributions as PluginBlock[] | undefined) ?? [];

  if (contributions.length === 0) return null;

  return (
    <PluginSlot
      contributions={contributions}
      pluginId={pluginId}
      testId={testId}
      onRunCommand={async (commandId, params) => {
        if (!resourceId || !resourceType) return;

        await runCommand.mutateAsync({
          pluginId,
          commandId,
          resourceType,
          resourceId,
          params: JSON.stringify(params ?? {}),
        });
      }}
    />
  );
}

export function usePluginLinkContributions(slot: string) {
  const { data } = useQuery({
    ...Api.plugins.contributionsQueryOptions({ slot }),
  });

  const contributions = (data?.contributions as PluginBlock[] | undefined) ?? [];

  return contributions
    .filter((block): block is Extract<PluginBlock, { type: "link" }> => block.type === "link")
    .map((link) => ({ label: link.label, url: link.url }));
}
