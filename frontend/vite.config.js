import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";

export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    proxy: {
      "/api": {
      target: "http://127.0.0.1:5123",
        changeOrigin: true,
        secure: true,
        headers: { "ngrok-skip-browser-warning": "true" },
      },
    },
  },
});