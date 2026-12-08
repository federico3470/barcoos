/* Barco Store — lógica de la interfaz. */

"use strict";

const TOKEN = document.querySelector('meta[name="barco-token"]').content;
const $ = (selector) => document.querySelector(selector);
const $$ = (selector) => Array.from(document.querySelectorAll(selector));

const state = {
  catalog: [],
  categories: [],
  installed: {},
  extras: [],
  system: null,
  flatpak: true,
  flatpakVersion: "",
  flathub: true,
  tab: "discover",
  category: "all",
  query: "",
  detailApp: null,
  activeJob: null,
  jobTimer: null,
  toastTimer: null,
  loaded: false,
};

const paletteState = {
  items: [],
  index: 0,
  returnFocus: null,
};

const ICONS = {
  all: '<rect x="3.5" y="3.5" width="7" height="7" rx="2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2"/><rect x="13.5" y="13.5" width="7" height="7" rx="2"/>',
  internet: '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12h17M12 3.5c2.4 2.3 3.6 5.2 3.6 8.5S14.4 18.2 12 20.5c-2.4-2.3-3.6-5.2-3.6-8.5S9.6 5.8 12 3.5Z"/>',
  comunicacion: '<path d="M4 5.5h16v10H9l-5 4z"/><path d="M8 9.5h8M8 12.5h5"/>',
  productividad: '<rect x="3" y="7.5" width="18" height="12" rx="2"/><path d="M9 7.5V6a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v1.5M3 12h18"/>',
  diseno: '<path d="M12 3.5a8.5 8.5 0 1 0 0 17h1.2a1.8 1.8 0 0 0 1.3-3.1 1.8 1.8 0 0 1 1.3-3.1h1.8a2.9 2.9 0 0 0 2.9-2.9c0-4.4-3.8-7.9-8.5-7.9Z"/><circle cx="7.8" cy="10" r="1"/><circle cx="10.5" cy="7" r="1"/><circle cx="15" cy="7.4" r="1"/>',
  multimedia: '<circle cx="12" cy="12" r="8.5"/><path d="M10 8.5l6 3.5-6 3.5z"/>',
  desarrollo: '<path d="m8 8-4 4 4 4M16 8l4 4-4 4M13.5 5l-3 14"/>',
  juegos: '<path d="M7.5 8h9a5 5 0 0 1 4.7 6.7l-.8 2.3a2.2 2.2 0 0 1-3.7.8l-1.9-2.3h-5.6l-1.9 2.3a2.2 2.2 0 0 1-3.7-.8l-.8-2.3A5 5 0 0 1 7.5 8Z"/><path d="M8 11v3M6.5 12.5h3M16 11.5h.01M18 13.5h.01"/>',
  educacion: '<path d="M4 5.5h6a2 2 0 0 1 2 2v12a2.5 2.5 0 0 0-2.5-2.5H4zM20 5.5h-6a2 2 0 0 0-2 2v12a2.5 2.5 0 0 1 2.5-2.5H20z"/>',
  utilidades: '<path d="M14.5 6.5a4.5 4.5 0 0 0-5.9 5.9l-5.1 5.1a1.7 1.7 0 0 0 2.4 2.4l5.1-5.1a4.5 4.5 0 0 0 5.9-5.9l-2.6 2.6-2.4-.6-.6-2.4z"/>',
};

function iconSvg(id) {
  const path = ICONS[id] || ICONS.utilidades;
  return `<svg viewBox="0 0 24 24" aria-hidden="true">${path}</svg>`;
}

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (char) => {
    switch (char) {
      case "&": return "&amp;";
      case "<": return "&lt;";
      case ">": return "&gt;";
      case '"': return "&quot;";
      case "'": return "&#39;";
      default: return char;
    }
  });
}

function normalize(value) {
  return String(value)
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .trim();
}

async function api(path, options = {}) {
  const opts = { ...options };
  opts.headers = { ...(options.headers || {}) };
  opts.headers["X-Barco-Token"] = TOKEN;
  if (opts.body) {
    opts.headers["Content-Type"] = "application/json";
  }
  const response = await fetch(path, opts);
  let data = {};
  try {
    data = await response.json();
  } catch (_) {
    data = {};
  }
  if (!response.ok) {
    throw new Error(data.error || `La operación falló (${response.status}).`);
  }
  return data;
}

function showToast(message, isError = false, duration = 3600) {
  const toast = $("#toast");
  if (state.toastTimer) {
    clearTimeout(state.toastTimer);
  }
  toast.textContent = message;
  toast.classList.toggle("is-error", isError);
  toast.classList.remove("hidden");
  state.toastTimer = setTimeout(() => toast.classList.add("hidden"), duration);
}

function skeletons(count = 6) {
  return Array.from({ length: count }, () => '<div class="skeleton-card" aria-hidden="true"></div>').join("");
}

function showSkeletons() {
  $("#featured-grid").innerHTML = skeletons(4);
  $("#apps-grid").innerHTML = skeletons(6);
}

function appById(appId) {
  return (
    state.catalog.find((app) => app.id === appId) ||
    state.extras.find((app) => app.id === appId) ||
    null
  );
}

function installedInfo(appId) {
  return state.installed[appId] || null;
}

function formatBytes(bytes) {
  const value = Number(bytes);
  if (!Number.isFinite(value) || value <= 0) {
    return "—";
  }
  const units = ["B", "KB", "MB", "GB", "TB"];
  let amount = value;
  let unit = 0;
  while (amount >= 1024 && unit < units.length - 1) {
    amount /= 1024;
    unit += 1;
  }
  const decimals = amount >= 100 || unit === 0 ? 0 : 1;
  return `${amount.toFixed(decimals).replace(".", ",")} ${units[unit]}`;
}

function formatUptime(seconds) {
  const total = Math.floor(Number(seconds));
  if (!Number.isFinite(total) || total <= 0) {
    return "Recién encendido";
  }
  const days = Math.floor(total / 86400);
  const hours = Math.floor((total % 86400) / 3600);
  const minutes = Math.floor((total % 3600) / 60);
  if (days > 0) {
    return `${days} d ${hours} h`;
  }
  if (hours > 0) {
    return `${hours} h ${minutes} min`;
  }
  return `${minutes} min`;
}

function appCard(app, index = 0) {
  const installed = installedInfo(app.id);
  const img = app.icon_url
    ? `<img class="app-icon" src="${escapeHtml(app.icon_url)}" alt="" loading="lazy" decoding="async">`
    : "";
  const wrapClass = app.icon_url ? "app-icon-wrap" : "app-icon-wrap no-img";
  const initial = escapeHtml((app.name || "?").trim().charAt(0).toUpperCase());

  let badge = '<span class="app-origin">Flathub</span>';
  let button = `<button class="button button-primary button-small" type="button" data-action="install" data-id="${escapeHtml(app.id)}">Instalar</button>`;

  if (app.bundled && !installed) {
    badge = '<span class="badge badge-included">Incluida</span>';
    button = "";
  } else if (installed) {
    badge = '<span class="badge badge-installed">Instalada</span>';
    button = `<button class="button button-ghost button-small" type="button" data-action="launch" data-id="${escapeHtml(app.id)}">Abrir</button>`;
  }

  return `
    <article class="app-card" tabindex="0" role="button" data-id="${escapeHtml(app.id)}"
             style="--i:${index}"
             aria-label="Ver detalles de ${escapeHtml(app.name)}">
      <div class="app-card-top">
        <div class="${wrapClass}" data-initial="${initial}">${img}</div>
        <div class="app-meta">
          <h3>${escapeHtml(app.name)}</h3>
          <span class="app-category">${escapeHtml(app.category_name || "Aplicación")}</span>
        </div>
      </div>
      <p class="app-summary">${escapeHtml(app.summary || "")}</p>
      <div class="card-foot">
        ${badge}
        ${button}
      </div>
    </article>`;
}

function extraCard(extra, index = 0) {
  const initial = escapeHtml((extra.name || "?").trim().charAt(0).toUpperCase());
  return `
    <article class="app-card" tabindex="0" role="button" data-id="${escapeHtml(extra.id)}"
             style="--i:${index}"
             aria-label="Ver detalles de ${escapeHtml(extra.name)}">
      <div class="app-card-top">
        <div class="app-icon-wrap no-img" data-initial="${initial}"></div>
        <div class="app-meta">
          <h3>${escapeHtml(extra.name)}</h3>
          <span class="app-category">Flatpak · ${escapeHtml(extra.origin || "otro origen")}</span>
        </div>
      </div>
      <p class="app-summary">Aplicación Flatpak instalada fuera del catálogo de Barco Store.</p>
      <div class="card-foot">
        <span class="badge badge-installed">Instalada</span>
        <button class="button button-ghost button-small" type="button" data-action="launch" data-id="${escapeHtml(extra.id)}">Abrir</button>
      </div>
    </article>`;
}

function wireIcons(container) {
  container.querySelectorAll(".app-icon-wrap, .palette-avatar").forEach((wrap) => {
    const img = wrap.querySelector("img");
    if (!img) {
      return;
    }
    const mark = () => wrap.classList.add("no-img");
    img.addEventListener("error", mark, { once: true });
    if (img.complete && img.naturalWidth === 0) {
      mark();
    }
  });
}

function renderCategories() {
  const list = $("#category-list");
  const counts = {};
  state.catalog.forEach((app) => {
    counts[app.category] = (counts[app.category] || 0) + 1;
  });

  const entries = [{ id: "all", name: "Todas", count: state.catalog.length }].concat(
    state.categories.map((cat) => ({
      id: cat.id,
      name: cat.name,
      count: counts[cat.id] || 0,
    }))
  );

  list.innerHTML = entries
    .map(
      (entry) => `
      <button class="category-button${state.category === entry.id ? " is-active" : ""}"
              type="button" data-category="${escapeHtml(entry.id)}"
              aria-pressed="${state.category === entry.id ? "true" : "false"}">
        ${iconSvg(entry.id)}
        <span>${escapeHtml(entry.name)}</span>
        <span class="cat-count">${entry.count}</span>
      </button>`
    )
    .join("");
}

function renderCounts() {
  const total = Object.keys(state.installed).length;
  $("#installed-count").textContent = String(total);
}

function renderNotice() {
  const notice = $("#flatpak-notice");
  if (!state.flatpak) {
    notice.innerHTML =
      "<strong>Flatpak no está disponible.</strong>" +
      "<span>Instálalo con <code>sudo pacman -S flatpak</code> y vuelve a abrir Barco Store.</span>";
    notice.classList.remove("hidden");
    return;
  }
  if (!state.flathub) {
    notice.innerHTML =
      "<strong>Flathub todavía no está configurado.</strong>" +
      "<span>Se añadirá automáticamente la primera vez que instales una aplicación.</span>";
    notice.classList.remove("hidden");
    return;
  }
  notice.classList.add("hidden");
}

function matchesQuery(app, query) {
  if (!query) {
    return true;
  }
  return [app.name, app.summary, app.description, app.category_name]
    .join(" ")
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .includes(query);
}

function renderDiscover() {
  const query = normalize(state.query);
  const filtered = state.catalog.filter((app) => {
    if (state.category !== "all" && app.category !== state.category) {
      return false;
    }
    return matchesQuery(app, query);
  });

  const showFeatured = !query && state.category === "all";
  $("#featured-block").classList.toggle("hidden", !showFeatured);

  if (showFeatured) {
    $("#featured-grid").innerHTML = state.catalog
      .filter((app) => app.featured)
      .slice(0, 4)
      .map((app, index) => appCard(app, index))
      .join("");
  }

  const rest = showFeatured ? filtered.filter((app) => !app.featured) : filtered;
  const selectedCategory = state.categories.find(
    (cat) => cat.id === state.category
  );
  $("#catalog-eyebrow").textContent = showFeatured
    ? "Todo el catálogo"
    : query
    ? "Resultados de búsqueda"
    : "Categoría";
  $("#catalog-title").textContent = showFeatured
    ? "Más aplicaciones"
    : query
    ? "Resultados"
    : selectedCategory
    ? selectedCategory.name
    : "Aplicaciones";

  $("#result-count").textContent =
    filtered.length === 1 ? "1 aplicación" : `${filtered.length} aplicaciones`;

  $("#apps-grid").innerHTML = rest.map((app, index) => appCard(app, index)).join("");
  $("#empty-state").classList.toggle("hidden", filtered.length > 0);
  $("#apps-grid").classList.toggle("hidden", filtered.length === 0);

  wireIcons($("#featured-grid"));
  wireIcons($("#apps-grid"));
}

function renderInstalled() {
  const installedCatalog = state.catalog.filter((app) => installedInfo(app.id));
  const extraApps = state.extras;

  $("#installed-result-count").textContent =
    installedCatalog.length + extraApps.length === 1
      ? "1 aplicación"
      : `${installedCatalog.length + extraApps.length} aplicaciones`;

  $("#installed-grid").innerHTML = installedCatalog
    .map((app, index) => appCard(app, index))
    .join("");
  $("#installed-empty").classList.toggle(
    "hidden",
    installedCatalog.length + extraApps.length > 0
  );
  $("#installed-grid").classList.toggle("hidden", installedCatalog.length === 0);

  $("#extras-block").classList.toggle("hidden", extraApps.length === 0);
  $("#extras-grid").innerHTML = extraApps
    .map((extra, index) => extraCard(extra, index))
    .join("");

  wireIcons($("#installed-grid"));
  wireIcons($("#extras-grid"));
}

function systemCard(label, value, detail, meter) {
  const bar = Number.isFinite(meter)
    ? `<div class="system-meter" aria-hidden="true"><span style="width:${Math.max(2, Math.min(100, meter))}%"></span></div>`
    : "";
  return `
    <article class="system-card" style="--i:0">
      <p class="system-label">${escapeHtml(label)}</p>
      <p class="system-value">${escapeHtml(value)}</p>
      ${detail ? `<p class="system-detail">${escapeHtml(detail)}</p>` : ""}
      ${bar}
    </article>`;
}

function renderSystem() {
  const info = state.system || {};
  $("#system-os-name").textContent = info.os_name || "BarcoOS";
  $("#system-os-version").textContent =
    info.os_version || "Navega libre · Edición Marea";

  const diskTotal = Number(info.disk_total);
  const diskFree = Number(info.disk_free);
  const diskUsed = diskTotal > 0 ? diskTotal - diskFree : NaN;
  const usedPercent = diskTotal > 0 ? (diskUsed / diskTotal) * 100 : NaN;

  const cards = [
    systemCard(
      "Sistema",
      info.os_name || "BarcoOS",
      info.os_version || "Edición Marea",
    ),
    systemCard("Núcleo", info.kernel || "—", "Linux"),
    systemCard(
      "Encendido",
      state.system ? formatUptime(info.uptime) : "—",
      "Tiempo desde el arranque"
    ),
    systemCard(
      "Almacenamiento",
      Number.isFinite(diskUsed) ? formatBytes(diskUsed) : "—",
      Number.isFinite(diskFree) ? `${formatBytes(diskFree)} libres de ${formatBytes(diskTotal)}` : "Sin datos",
      Number.isFinite(usedPercent) ? usedPercent : undefined,
    ),
    systemCard(
      "Aplicaciones",
      String(Object.keys(state.installed).length),
      `de ${state.catalog.length} en el catálogo`,
    ),
    systemCard(
      "Flatpak",
      state.flatpak ? state.flatpakVersion || "Disponible" : "No disponible",
      state.flathub ? "Flathub conectado" : "Flathub sin configurar",
    ),
  ];

  if (info.hostname) {
    cards.push(systemCard("Equipo", info.hostname, info.cpu || "BarcoOS"));
  }

  $("#system-grid").innerHTML = cards
    .map((card, index) => card.replace('style="--i:0"', `style="--i:${index}"`))
    .join("");
}

function renderView(animate = true) {
  const views = {
    discover: $("#discover-view"),
    installed: $("#installed-view"),
    system: $("#system-view"),
  };
  Object.entries(views).forEach(([key, element]) => {
    const active = key === state.tab;
    element.classList.toggle("hidden", !active);
    element.classList.remove("view-enter");
    if (active && animate && state.loaded) {
      void element.offsetWidth;
      element.classList.add("view-enter");
    }
  });

  $$(".tab").forEach((tab) => {
    const active = tab.dataset.tab === state.tab;
    tab.classList.toggle("is-active", active);
    tab.setAttribute("aria-selected", active ? "true" : "false");
  });

  if (state.tab === "discover") {
    renderDiscover();
  } else if (state.tab === "installed") {
    renderInstalled();
  } else {
    renderSystem();
  }
}

function renderAll() {
  renderCounts();
  renderCategories();
  renderNotice();
  renderSystem();
  renderView(false);
  $("#update-button").disabled = !state.flatpak;
  if (state.detailApp && $("#detail-dialog").open) {
    fillDetail(appById(state.detailApp.id));
  }
}

async function loadState() {
  try {
    const data = await api("/api/state");
    state.catalog = data.catalog || [];
    state.categories = data.categories || [];
    state.installed = data.installed || {};
    state.extras = data.extras || [];
    state.system = data.system || null;
    state.flatpak = Boolean(data.flatpak);
    state.flatpakVersion = data.flatpak_version || "";
    state.flathub = Boolean(data.flathub);
    state.loaded = true;
    renderAll();
  } catch (error) {
    state.loaded = true;
    $("#featured-block").classList.add("hidden");
    $("#apps-grid").innerHTML = `
      <div class="empty-state">
        <div class="empty-mark">⚓</div>
        <h3>No se pudo cargar la tienda</h3>
        <p>${escapeHtml(error.message)}</p>
        <button class="button button-ghost" type="button" id="retry-load">Reintentar</button>
      </div>`;
    showToast(error.message, true, 6000);
  }
}

function detailStatusHtml(app, installed) {
  const parts = [];
  if (installed) {
    parts.push('<span class="badge badge-installed">Instalada</span>');
    if (installed.version) {
      parts.push(`<span>Versión ${escapeHtml(installed.version)}</span>`);
    }
    parts.push(
      `<span>Instalación ${installed.installation === "user" ? "del usuario" : "del sistema"}</span>`
    );
    if (installed.origin) {
      parts.push(`<span>Origen: ${escapeHtml(installed.origin)}</span>`);
    }
  } else if (app.bundled) {
    parts.push('<span class="badge badge-included">Incluida en BarcoOS</span>');
    parts.push("<span>Ya forma parte de la base del sistema.</span>");
  } else {
    parts.push("<span>Disponible en Flathub</span>");
    parts.push("<span>Se instalará como aplicación Flatpak del sistema.</span>");
  }
  return parts.join("");
}

function fillDetail(app) {
  if (!app) {
    return;
  }
  state.detailApp = app;
  const installed = installedInfo(app.id);
  const dialog = $("#detail-dialog");

  $("#detail-category").textContent = app.category_name || "Aplicación";
  $("#detail-name").textContent = app.name;
  $("#detail-summary").textContent = app.summary || "";
  $("#detail-description").textContent =
    app.description || app.summary || "Sin descripción disponible.";
  $("#detail-status").innerHTML = detailStatusHtml(app, installed);

  const wrap = $("#detail-icon-wrap");
  const image = $("#detail-icon");
  wrap.dataset.initial = (app.name || "?").trim().charAt(0).toUpperCase();
  wrap.classList.toggle("no-img", !app.icon_url);
  if (app.icon_url) {
    image.src = app.icon_url;
    image.alt = "";
    image.onerror = () => wrap.classList.add("no-img");
  } else {
    image.removeAttribute("src");
  }

  const action = $("#detail-action");
  const remove = $("#detail-remove");
  action.className = "button button-primary";
  action.disabled = false;
  action.dataset.mode = "";

  if (installed) {
    action.textContent = "Abrir";
    action.dataset.mode = "launch";
    remove.classList.remove("hidden");
  } else if (app.bundled) {
    action.textContent = "Incluida en BarcoOS";
    action.disabled = true;
    remove.classList.add("hidden");
  } else {
    action.textContent = "Instalar";
    action.dataset.mode = "install";
    remove.classList.add("hidden");
  }

  if (!dialog.open) {
    dialog.showModal();
  }
}

function openDetail(appId) {
  const app = appById(appId);
  if (!app) {
    showToast("No se encontró esa aplicación.", true);
    return;
  }
  fillDetail(app);
}

function closeDetail() {
  const dialog = $("#detail-dialog");
  if (dialog.open) {
    dialog.close();
  }
  state.detailApp = null;
}

function jobTitle(kind, appId) {
  const app = appById(appId);
  const name = app ? app.name : appId;
  if (kind === "install") {
    return `Instalando ${name}…`;
  }
  if (kind === "remove") {
    return `Desinstalando ${name}…`;
  }
  if (kind === "update") {
    return "Actualizando aplicaciones…";
  }
  return "Trabajando…";
}

function setJobBusy(busy) {
  document.body.classList.toggle("job-active", busy);
  $("#update-button").disabled = busy || !state.flatpak;
  $("#system-update").disabled = busy || !state.flatpak;
}

function showJob(job, title) {
  state.activeJob = job.id;
  state.jobKind = job.kind;
  state.jobAppId = job.app_id;
  setJobBusy(true);

  const panel = $("#job-panel");
  panel.className = "job-panel";
  $("#job-title").textContent = title;
  $("#job-log").textContent = (job.log || []).join("\n");
  $("#job-error").classList.add("hidden");
  $("#job-error").textContent = "";
  panel.classList.remove("hidden");

  pollJob(job.id);
}

function stopJobPolling() {
  if (state.jobTimer) {
    clearTimeout(state.jobTimer);
    state.jobTimer = null;
  }
}

function finishJob(job) {
  const panel = $("#job-panel");
  if (job.status === "error") {
    panel.classList.add("is-error");
    $("#job-title").textContent = "No se pudo completar";
    $("#job-error").textContent =
      job.error || "Revisa el registro y vuelve a intentarlo.";
    $("#job-error").classList.remove("hidden");
    state.activeJob = null;
    setJobBusy(false);
    showToast(job.error || "La operación falló.", true, 6000);
    loadState();
    return;
  }

  panel.classList.add("is-done");
  $("#job-title").textContent = "Listo";
  state.activeJob = null;
  setJobBusy(false);
  showToast("Operación completada.", false, 2400);
  setTimeout(() => {
    if (!state.activeJob) {
      panel.classList.add("hidden");
    }
  }, 2800);
  loadState();
}

function pollJob(jobId) {
  stopJobPolling();
  const tick = async () => {
    try {
      const data = await api(`/api/jobs/${jobId}`);
      const job = data.job;
      $("#job-log").textContent = (job.log || []).join("\n");
      const log = $("#job-log");
      log.scrollTop = log.scrollHeight;
      if (job.status === "done" || job.status === "error") {
        finishJob(job);
      } else {
        state.jobTimer = setTimeout(tick, 650);
      }
    } catch (error) {
      state.jobTimer = setTimeout(tick, 1600);
    }
  };
  tick();
}

async function startJob(path, appId, title) {
  if (state.activeJob) {
    showToast("Espera a que termine la operación actual.", true);
    return;
  }
  try {
    const payload = appId ? { app_id: appId } : {};
    const data = await api(path, {
      method: "POST",
      body: JSON.stringify(payload),
    });
    showJob(data.job, title);
  } catch (error) {
    showToast(error.message, true, 5500);
  }
}

async function handleAction(action, appId) {
  const app = appById(appId);
  if (action === "install") {
    await startJob("/api/install", appId, `Instalando ${app ? app.name : appId}…`);
    return;
  }
  if (action === "launch") {
    try {
      await api("/api/launch", {
        method: "POST",
        body: JSON.stringify({ app_id: appId }),
      });
      showToast(`Abriendo ${app ? app.name : appId}…`, false, 2200);
    } catch (error) {
      showToast(error.message, true, 5000);
    }
    return;
  }
  if (action === "remove") {
    const name = app ? app.name : appId;
    if (!window.confirm(`¿Desinstalar ${name} del sistema?`)) {
      return;
    }
    closeDetail();
    await startJob("/api/remove", appId, `Desinstalando ${name}…`);
    return;
  }
  if (action === "update") {
    await startJob("/api/update", null, "Actualizando aplicaciones…");
  }
}

function clearFilters() {
  state.query = "";
  state.category = "all";
  $("#search").value = "";
  renderCategories();
  renderDiscover();
}

/* --- Menú rápido -------------------------------------------------------- */

function paletteCommands() {
  return [
    {
      kind: "Acción",
      name: "Actualizar aplicaciones",
      sub: "Flatpak · instalación del sistema",
      disabled: !state.flatpak,
      run: () => handleAction("update", ""),
    },
    {
      kind: "Acción",
      name: "Ver instaladas",
      sub: "Tus aplicaciones de Barco Store",
      run: () => {
        state.tab = "installed";
        renderView();
      },
    },
    {
      kind: "Acción",
      name: "Centro del sistema",
      sub: "Estado de BarcoOS",
      run: () => {
        state.tab = "system";
        renderView();
      },
    },
    {
      kind: "Enlace",
      name: "Abrir Flathub",
      sub: "flathub.org en el navegador",
      run: () => window.open("https://flathub.org", "_blank", "noopener"),
    },
  ];
}

function paletteEntries(query) {
  const q = normalize(query);
  const items = [];

  if (!q) {
    Object.keys(state.installed)
      .map((appId) => appById(appId))
      .filter(Boolean)
      .slice(0, 4)
      .forEach((app) => {
        items.push({
          kind: "Instalada",
          name: app.name,
          sub: app.summary || app.category_name,
          icon: app.icon_url,
          run: () => openDetail(app.id),
        });
      });
  }

  paletteCommands()
    .filter((command) => !q || normalize(`${command.name} ${command.sub}`).includes(q))
    .forEach((command) => items.push(command));

  state.categories
    .filter((cat) => !q || normalize(cat.name).includes(q))
    .forEach((cat) => {
      items.push({
        kind: "Categoría",
        name: cat.name,
        sub: "Filtrar el catálogo",
        run: () => {
          state.tab = "discover";
          state.category = cat.id;
          state.query = "";
          $("#search").value = "";
          renderCategories();
          renderView();
        },
      });
    });

  state.catalog
    .filter((app) => !q || matchesQuery(app, q))
    .sort((a, b) => {
      const aStarts = normalize(a.name).startsWith(q) ? 0 : 1;
      const bStarts = normalize(b.name).startsWith(q) ? 0 : 1;
      return aStarts - bStarts;
    })
    .slice(0, 9)
    .forEach((app) => {
      items.push({
        kind: installedInfo(app.id) ? "Instalada" : app.bundled ? "Incluida" : "Flathub",
        name: app.name,
        sub: app.summary || app.category_name,
        icon: app.icon_url,
        run: () => openDetail(app.id),
      });
    });

  return items.slice(0, 12);
}

function renderPalette() {
  const input = $("#palette-input");
  const list = $("#palette-list");
  paletteState.items = paletteEntries(input.value);
  paletteState.index = Math.min(paletteState.index, Math.max(0, paletteState.items.length - 1));

  if (!paletteState.items.length) {
    list.innerHTML = `<div class="palette-empty">Sin resultados para “${escapeHtml(input.value)}”.</div>`;
    return;
  }

  list.innerHTML = paletteState.items
    .map((item, index) => {
      const initial = escapeHtml((item.name || "?").trim().charAt(0).toUpperCase());
      const avatar = item.icon
        ? `<img src="${escapeHtml(item.icon)}" alt="" loading="lazy" decoding="async">`
        : "";
      const avatarClass = item.icon ? "palette-avatar" : "palette-avatar no-img";
      return `
        <button class="palette-item${index === paletteState.index ? " is-active" : ""}" type="button"
                role="option" aria-selected="${index === paletteState.index}"
                data-palette-index="${index}" ${item.disabled ? "disabled" : ""}>
          <span class="${avatarClass}" data-initial="${initial}">${avatar}</span>
          <span class="palette-text">
            <span class="palette-name">${escapeHtml(item.name)}</span>
            <span class="palette-sub">${escapeHtml(item.sub || "")}</span>
          </span>
          <span class="palette-kind">${escapeHtml(item.kind)}</span>
        </button>`;
    })
    .join("");

  wireIcons(list);
  const active = list.querySelector(".is-active");
  if (active) {
    active.scrollIntoView({ block: "nearest" });
  }
}

function openPalette() {
  const layer = $("#palette-layer");
  if (!layer.classList.contains("hidden")) {
    return;
  }
  paletteState.returnFocus = document.activeElement;
  paletteState.index = 0;
  $("#palette-input").value = "";
  renderPalette();
  layer.classList.remove("hidden");
  $("#palette-input").focus();
}

function closePalette() {
  const layer = $("#palette-layer");
  if (layer.classList.contains("hidden")) {
    return;
  }
  layer.classList.add("hidden");
  if (paletteState.returnFocus && paletteState.returnFocus.focus) {
    paletteState.returnFocus.focus();
  }
  paletteState.returnFocus = null;
}

function runPaletteItem(index) {
  const item = paletteState.items[index];
  if (!item || item.disabled) {
    return;
  }
  closePalette();
  item.run();
}

function movePalette(delta) {
  const total = paletteState.items.length;
  if (!total) {
    return;
  }
  paletteState.index = (paletteState.index + delta + total) % total;
  renderPalette();
}

/* --- Eventos ------------------------------------------------------------ */

document.addEventListener("click", (event) => {
  const paletteItem = event.target.closest("[data-palette-index]");
  if (paletteItem) {
    runPaletteItem(Number(paletteItem.dataset.paletteIndex));
    return;
  }

  if (event.target.closest("#palette-button")) {
    openPalette();
    return;
  }

  if (event.target.closest("#system-refresh")) {
    showToast("Actualizando datos del sistema…", false, 1800);
    loadState();
    return;
  }

  if (event.target.closest("#system-update")) {
    handleAction("update", "");
    return;
  }

  if (event.target.closest("#system-discover")) {
    state.tab = "discover";
    renderView();
    return;
  }

  const action = event.target.closest("[data-action]");
  if (action) {
    event.preventDefault();
    event.stopPropagation();
    handleAction(action.dataset.action, action.dataset.id);
    return;
  }

  const category = event.target.closest("[data-category]");
  if (category) {
    state.category = category.dataset.category;
    state.tab = "discover";
    renderCategories();
    renderView();
    return;
  }

  const tab = event.target.closest("[data-tab]");
  if (tab) {
    state.tab = tab.dataset.tab;
    renderView();
    return;
  }

  if (event.target.closest("#retry-load")) {
    showSkeletons();
    loadState();
    return;
  }

  const card = event.target.closest(".app-card");
  if (card) {
    openDetail(card.dataset.id);
    return;
  }

  if (event.target.closest("#clear-filters")) {
    clearFilters();
    return;
  }

  if (event.target.closest("#featured-button")) {
    state.tab = "discover";
    state.category = "all";
    state.query = "";
    $("#search").value = "";
    renderCategories();
    renderView();
    $("#featured-block").scrollIntoView({ behavior: "smooth", block: "start" });
    return;
  }

  if (event.target.closest("#discover-button")) {
    state.tab = "discover";
    renderView();
    return;
  }

  if (event.target.closest("#update-button")) {
    handleAction("update", "");
    return;
  }

  if (event.target === $("#palette-layer")) {
    closePalette();
  }
});

document.addEventListener("keydown", (event) => {
  if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "k") {
    event.preventDefault();
    if ($("#palette-layer").classList.contains("hidden")) {
      openPalette();
    } else {
      closePalette();
    }
    return;
  }

  if (!$("#palette-layer").classList.contains("hidden")) {
    if (event.key === "Escape") {
      event.preventDefault();
      closePalette();
      return;
    }
    if (event.key === "ArrowDown") {
      event.preventDefault();
      movePalette(1);
      return;
    }
    if (event.key === "ArrowUp") {
      event.preventDefault();
      movePalette(-1);
      return;
    }
    if (event.key === "Enter") {
      event.preventDefault();
      runPaletteItem(paletteState.index);
      return;
    }
  }

  if (event.key !== "Enter" && event.key !== " ") {
    return;
  }
  if (event.target.closest("button, a, input")) {
    return;
  }
  const card = event.target.closest(".app-card");
  if (card) {
    event.preventDefault();
    openDetail(card.dataset.id);
  }
});

$("#search").addEventListener("input", (event) => {
  state.query = event.target.value;
  renderDiscover();
});

$("#palette-input").addEventListener("input", () => {
  paletteState.index = 0;
  renderPalette();
});

$("#detail-close").addEventListener("click", closeDetail);
$("#detail-dismiss").addEventListener("click", closeDetail);

$("#detail-dialog").addEventListener("click", (event) => {
  if (event.target === $("#detail-dialog")) {
    closeDetail();
  }
});

$("#detail-action").addEventListener("click", () => {
  const app = state.detailApp;
  const mode = $("#detail-action").dataset.mode;
  if (!app || !mode) {
    return;
  }
  closeDetail();
  handleAction(mode, app.id);
});

$("#detail-remove").addEventListener("click", () => {
  const app = state.detailApp;
  if (!app) {
    return;
  }
  handleAction("remove", app.id);
});

$("#job-close").addEventListener("click", () => {
  $("#job-panel").classList.add("hidden");
  if (!state.activeJob) {
    stopJobPolling();
  }
});

window.addEventListener("beforeunload", () => {
  stopJobPolling();
});

/* --- Arranque ----------------------------------------------------------- */

showSkeletons();
loadState();
