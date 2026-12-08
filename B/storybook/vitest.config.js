import { fileURLToPath } from "node:url";
import { storybookTest } from "@storybook/addon-vitest/vitest-plugin";
import { playwright } from "@vitest/browser-playwright";
import { defineConfig } from "vitest/config";

// Läuft im Playwright-Container v1.65.1 mit dessen gebündeltem Chromium.
export default defineConfig({
  plugins: [storybookTest({ configDir: fileURLToPath(new URL("./.storybook", import.meta.url)) })],
  test: {
    name: "storybook",
    browser: { enabled: true, headless: true, provider: playwright(), instances: [{ browser: "chromium" }] }
  }
});
