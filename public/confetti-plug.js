// public/confetti-plug.js — Vanilla ESM island hydrated by Quartz.Npm_plug
// Dynamically loads canvas-confetti@1.9.3 from esm.sh on click with zero Worker DataCloneError.
export function mount(el, props = {}) {
  const count = Number(props.particleCount || 65);
  const spread = Number(props.spread || 75);
  el.innerHTML = "";
  const wrap = document.createElement("div");
  wrap.style.cssText =
    "display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px;padding:12px 14px;border-radius:10px;background:#0c1020;border:1px solid rgba(129,140,248,0.24);";

  const meta = document.createElement("div");
  meta.style.cssText = "display:flex;flex-direction:column;gap:2px;";
  const title = document.createElement("span");
  title.textContent = "ESM Island Mounted";
  title.style.cssText = "font-size:12px;font-weight:700;color:#f8fafc;";
  const sub = document.createElement("span");
  sub.textContent = `esm.sh/canvas-confetti@1.9.3 · ${count} particles · ${spread} deg`;
  sub.style.cssText = "font-size:11px;font-family:var(--qp-font-mono);color:#2dd4bf;";
  meta.append(title, sub);

  const btn = document.createElement("button");
  btn.type = "button";
  btn.textContent = "Launch Confetti";
  btn.style.cssText =
    "padding:7px 14px;border-radius:8px;background:#14b8a6;color:#020617;border:0;font-size:12px;font-weight:700;cursor:pointer;";

  btn.addEventListener("click", async () => {
    btn.textContent = "Loading ESM...";
    try {
      const mod = await import("https://esm.sh/canvas-confetti@1.9.3");
      const fire = mod.default || mod;
      if (typeof fire === "function") {
        fire({
          particleCount: count,
          spread,
          origin: { y: 0.65 },
          colors: ["#2dd4bf", "#60a5fa", "#818cf8", "#a78bfa"],
        });
      }
      btn.textContent = "Launch Again";
    } catch (_) {
      btn.textContent = "ESM Offline";
    }
  });

  wrap.append(meta, btn);
  el.appendChild(wrap);
}
