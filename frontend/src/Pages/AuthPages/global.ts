const apiBase = import.meta.env.VITE_API_BASE_URL;

export const BACK_URL = apiBase
  ? new URL(apiBase, window.location.origin).href.replace(/\/$/, "")
  : "https://localhost:5174";
