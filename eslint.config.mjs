import js from "@eslint/js";
import globals from "globals";
import { defineConfig } from "eslint/config";

export default defineConfig([
  { ignores: ["public/", "node_modules/"] },
  {
     files: ["app/packs/**/*.js"],
     plugins: { js }, 
     extends: ["js/recommended"], 
      languageOptions: { globals: { ...globals.browser, ...globals.node, Turbo: "readonly" } } },
]);
