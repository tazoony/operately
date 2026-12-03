import * as React from "react";
import { useParams } from "react-router";
import { useTranslation } from "react-i18next";
import { Page as TurboUIPage, PluginSlot, type PluginBlock } from "turboui";
import { useQuery } from "@tanstack/react-query";

import Api from "@/api";
import { translationText } from "@/i18n";
import { PageModule } from "@/routes/types";
import { usePaths } from "@/routes/paths";
import * as Pages from "@/components/Pages";

export default { name: "PluginPage", loader: Pages.emptyLoader, Page } as PageModule;

function Page() {
  const { t } = useTranslation();
  const paths = usePaths();
  const { pluginId = "demo" } = useParams();
  const slot = `page:${pluginId}`;

  const { data, isLoading } = useQuery(Api.plugins.contributionsQueryOptions({ slot }));
  const contributions = (data?.contributions as PluginBlock[] | undefined) ?? [];

  return (
    <TurboUIPage
      title={translationText(t("Plugin"))}
      size="medium"
      testId="plugin-page"
      navigation={[{ to: paths.homePath(), label: t("Home") }]}
    >
      <div className="px-10 py-8 space-y-4">
        <div className="text-content-accent text-3xl font-extrabold capitalize">{pluginId}</div>
        {isLoading ? (
          <div className="text-content-dimmed">{t("Loading...")}</div>
        ) : (
          <PluginSlot contributions={contributions} pluginId={pluginId} testId="plugin-page-slot" />
        )}
      </div>
    </TurboUIPage>
  );
}
