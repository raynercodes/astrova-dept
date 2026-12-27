import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import App from "./App";
import "@fontsource/cormorant-garamond/latin-400.css"; // self-hosted brand serif (headings)
import "@fontsource/jost/latin-400.css"; // clean sans for everything you read
import "./styles.css";

const root = document.getElementById("root");
if (!root) throw new Error("index.html is missing #root");

createRoot(root).render(
  <StrictMode>
    <App />
  </StrictMode>,
);
