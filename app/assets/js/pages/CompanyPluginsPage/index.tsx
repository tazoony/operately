import * as React from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useTranslation } from "react-i18next";
import { Page as TurboUIPage, PrimaryButton, SecondaryButton, showErrorToast, showSuccessToast } from "turboui";

import Api from "@/api";
import { translationText } from "@/i18n";
import { PageModule } from "@/routes/types";
import { usePaths } from "@/routes/paths";
import * as Pages from "@/components/Pages";

export default { name: "CompanyPluginsPage", loader: Pages.emptyLoader, Page } as PageModule;

function Page() {
  const { t } = useTranslation();
  const paths = usePaths();
  const queryClient = useQueryClient();

  const { data, isLoading } = useQuery(Api.plugins.listQueryOptions({}));
  const setEnabled = useMutation({
    ...Api.plugins.setEnabledMutationOptions(),
    onSuccess: async () => {
      await queryClient.invalidateQueries({ queryKey: Api.plugins.listQueryKeyPrefix() });
      await queryClient.invalidateQueries({ queryKey: Api.plugins.contributionsQueryKeyPrefix() });
      showSuccessToast(t("Saved"), t("Plugin settings updated"));
    },
    onError: () => {
      showErrorToast(t("Error"), t("Could not update the plugin"));
    },
  });

  const plugins = data?.plugins ?? [];

  return (
    <TurboUIPage
      title={translationText(t("Plugins"))}
      size="small"
      testId="company-plugins-page"
      navigation={[{ to: paths.companyAdminPath(), label: t("Company Administration") }]}
    >
      <div className="px-10 py-8 space-y-6">
        <div>
          <div className="uppercase text-sm tracking-wide">{t("Company Administration")}</div>
          <div className="text-content-accent text-3xl font-extrabold">{t("Plugins")}</div>
          <p className="mt-2 text-content-dimmed">
            {t("Enable plugins for everyone in this company. Disabled plugins stay hidden.")}
          </p>
        </div>

        {isLoading ? (
          <div className="text-content-dimmed">{t("Loading...")}</div>
        ) : (
          <div className="space-y-3">
            {plugins.map((plugin) => (
              <div
                key={plugin.id}
                className="flex items-center justify-between border border-stroke-base rounded-lg px-4 py-3"
                data-test-id={`plugin-row-${plugin.id}`}
              >
                <div>
                  <div className="font-semibold">{plugin.name}</div>
                  <div className="text-sm text-content-dimmed">{plugin.id}</div>
                </div>
                {plugin.enabled ? (
                  <SecondaryButton
                    size="sm"
                    onClick={() => setEnabled.mutate({ pluginId: plugin.id, enabled: false })}
                    loading={setEnabled.isPending}
                    testId={`disable-plugin-${plugin.id}`}
                  >
                    {t("Disable")}
                  </SecondaryButton>
                ) : (
                  <PrimaryButton
                    size="sm"
                    onClick={() => setEnabled.mutate({ pluginId: plugin.id, enabled: true })}
                    loading={setEnabled.isPending}
                    testId={`enable-plugin-${plugin.id}`}
                  >
                    {t("Enable")}
                  </PrimaryButton>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </TurboUIPage>
  );
}
