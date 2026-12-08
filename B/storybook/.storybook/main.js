// React fest vorbündeln: Komponenten ohne eigenen React-Import scheitern sonst im Browser an
// „does not provide an export named 'default'“. Gilt für Storybook und die Vitest-Tests.
const react = ["react", "react-dom", "react-dom/client", "react/jsx-runtime", "react/jsx-dev-runtime"];

export default {
  stories: ["../src/**/*.stories.@(js|jsx)"],
  addons: ["@storybook/addon-vitest", "@storybook/addon-mcp"],
  framework: "@storybook/react-vite",
  features: { componentsManifest: true },
  core: { disableTelemetry: true },
  viteFinal: async (config) => ({
    ...config,
    optimizeDeps: { ...config.optimizeDeps, include: [...(config.optimizeDeps?.include ?? []), ...react] }
  })
};
