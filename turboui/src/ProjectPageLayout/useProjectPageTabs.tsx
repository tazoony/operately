import React from "react";
import { useTranslation } from "react-i18next";
import { IconClipboardText, IconListCheck, IconLogs, IconMessage, IconMessages } from "../icons";
import { useTabs, type TabsState } from "../Tabs";
import type { ProjectPageLayout } from "./index";

export type ProjectPageTabId = "overview" | "tasks" | "check-ins" | "discussions" | "docs-and-files" | "activity";

export interface ProjectPagePluginTab {
  id: string;
  label: string;
  href?: string;
}

export interface UseProjectPageTabsOptions {
  defaultTab: ProjectPageTabId | string;
  childrenCount: ProjectPageLayout.ChildrenCount;
  showDocsAndFiles: boolean;
  urlPath?: string;
  pluginTabs?: ProjectPagePluginTab[];
}

/**
 * Single source of truth for project-context page tabs (Project, Milestone, Task).
 * Child pages pass urlPath so tabs navigate to the project page.
 */
export function useProjectPageTabs({
  defaultTab,
  childrenCount,
  showDocsAndFiles,
  urlPath,
  pluginTabs = [],
}: UseProjectPageTabsOptions): TabsState {
  const { t } = useTranslation();

  return useTabs(
    defaultTab,
    [
      { id: "overview", label: t("Overview"), icon: <IconClipboardText size={14} /> },
      {
        id: "tasks",
        label: t("Tasks"),
        icon: <IconListCheck size={14} />,
        count: childrenCount.tasksCount,
      },
      {
        id: "check-ins",
        label: t("Check-ins"),
        icon: <IconMessage size={14} />,
        count: childrenCount.checkInsCount,
      },
      {
        id: "discussions",
        label: t("Discussions"),
        icon: <IconMessages size={14} />,
        count: childrenCount.discussionsCount,
      },
      {
        id: "docs-and-files",
        label: t("Docs & Files"),
        icon: <IconClipboardText size={14} />,
        count: childrenCount.docsAndFilesCount,
        hidden: !showDocsAndFiles,
      },
      { id: "activity", label: t("Activity"), icon: <IconLogs size={14} /> },
      ...pluginTabs.map((tab) => ({
        id: tab.id,
        label: tab.label,
        icon: <IconClipboardText size={14} />,
        to: tab.href,
      })),
    ],
    urlPath ? { urlPath } : undefined,
  );
}
