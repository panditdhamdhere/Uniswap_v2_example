import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}"
  ],
  theme: {
    extend: {
      colors: {
        background: "#020617",
        surface: "#020617",
        primary: {
          DEFAULT: "#22c55e",
          foreground: "#0f172a"
        },
        muted: {
          DEFAULT: "#0f172a",
          foreground: "#94a3b8"
        },
        border: "#1f2933"
      }
    }
  },
  plugins: []
};

export default config;


