import React from "react";
import { configure, render, screen } from "@testing-library/react";
import "@testing-library/jest-dom";
import { MemoryRouter } from "react-router";

import { setupTestCatalog } from "../../test/i18n";
import { PluginSlot } from "./index";
import type { PluginBlock } from "./types";

configure({ testIdAttribute: "data-test-id" });
setupTestCatalog();

function renderSlot(contributions: PluginBlock[]) {
  return render(
    <MemoryRouter>
      <PluginSlot contributions={contributions} />
    </MemoryRouter>,
  );
}

describe("PluginSlot", () => {
  it("renders a section with a link and badge", () => {
    renderSlot([
      {
        type: "section",
        id: "demo",
        title: "Demo",
        items: [
          {
            type: "link",
            label: "Issue #1",
            url: "/plugins/demo",
            badge: { type: "badge", label: "open", tone: "success" },
          },
        ],
      },
    ]);

    expect(screen.getByTestId("plugin-section-demo")).toBeInTheDocument();
    expect(screen.getByText("Issue #1")).toBeInTheDocument();
    expect(screen.getByTestId("plugin-badge")).toHaveTextContent("open");
  });

  it("renders section error state", () => {
    renderSlot([
      {
        type: "section",
        id: "demo",
        title: "Demo",
        error: "Unavailable",
        items: [],
      },
    ]);

    expect(screen.getByTestId("plugin-section-error-demo")).toHaveTextContent("Unavailable");
  });
});
