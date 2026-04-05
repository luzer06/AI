const state = {
  route: "landing",
  selectedDeskFilter: "all",
  selectedMemoryTab: "pinned",
  selectedEmotion: "all",
  selectedObjectId: null,
  settings: {
    tone: "gentle",
    memoryMode: "ask_before_saving",
    autoSuggestKeep: true,
    showEmotionTags: true,
  },
  messages: [
    { id: crypto.randomUUID(), role: "companion", text: "我在这里，今天最重的那一刻是什么？", emotion: "comfort", time: new Date() },
  ],
  objects: [],
};

const routes = ["landing", "chat", "desk", "memory", "settings"];
const quickChips = ["I feel anxious", "I need comfort", "Just stay with me", "I want to reflect"];
const deskFilters = [
  { id: "all", label: "All" },
  { id: "pinned", label: "Pinned" },
  { id: "folded", label: "On Hold" },
  { id: "archived", label: "Archived" },
];
const memoryTabs = ["pinned", "folded", "archived", "released"];
const emotionTags = ["all", "comfort", "anxious", "reflective", "grateful", "neutral"];

function render() {
  routes.forEach((route) => {
    const node = document.getElementById(route);
    node.classList.toggle("active", route === state.route);
  });

  renderLanding();
  renderChat();
  renderDesk();
  renderMemory();
  renderSettings();
  bindGlobalRouteButtons();
}

function renderLanding() {
  mountTemplate("landing", "tpl-landing");
}

function renderChat() {
  mountTemplate("chat", "tpl-chat");

  const list = document.getElementById("message-list");
  list.innerHTML = state.messages
    .map(
      (m) => `
      <article class="message ${m.role}" data-id="${m.id}">
        <div>${escapeHtml(m.text)}</div>
        ${state.settings.showEmotionTags ? `<small>${m.emotion}</small>` : ""}
        <div class="message-actions">
          <button data-action="keep" data-id="${m.id}">Keep</button>
          <button data-action="pin" data-id="${m.id}">Pin to desk</button>
          <button data-action="fold" data-id="${m.id}">Fold away</button>
          <button data-action="letgo" data-id="${m.id}">Let go</button>
        </div>
      </article>`
    )
    .join("");

  list.querySelectorAll("button[data-action]").forEach((btn) => {
    btn.addEventListener("click", () => handleMessageAction(btn.dataset.action, btn.dataset.id));
  });

  const chips = document.getElementById("emotion-chips");
  chips.innerHTML = quickChips.map((chip) => `<button data-chip="${chip}">${chip}</button>`).join("");
  chips.querySelectorAll("button[data-chip]").forEach((btn) => {
    btn.addEventListener("click", () => {
      document.getElementById("chat-input").value = btn.dataset.chip;
    });
  });

  document.getElementById("send-btn").addEventListener("click", sendMessage);
}

function renderDesk() {
  mountTemplate("desk", "tpl-desk");

  const filter = document.getElementById("desk-filter");
  filter.innerHTML = deskFilters
    .map((f) => `<button data-filter="${f.id}" class="${state.selectedDeskFilter === f.id ? "primary" : ""}">${f.label}</button>`)
    .join("");
  filter.querySelectorAll("button[data-filter]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.selectedDeskFilter = btn.dataset.filter;
      render();
    });
  });

  const shown = state.objects.filter((o) => {
    if (state.selectedDeskFilter === "all") return o.status !== "released";
    return o.status === state.selectedDeskFilter;
  });

  const canvas = document.getElementById("desk-canvas");
  if (!shown.length) {
    canvas.innerHTML = `<p class="muted">桌面还没有物件。去 Chat 里 Keep 一条对话试试。</p>`;
  } else {
    canvas.innerHTML = shown
      .map(
        (o) => `
      <article class="object-card" data-id="${o.id}">
        <strong>${escapeHtml(o.title)}</strong>
        <p>${escapeHtml(o.content)}</p>
        <div class="meta">${o.emotion} · ${o.status} · ${new Date(o.time).toLocaleString()}</div>
        <div class="message-actions">
          <button data-open-detail="${o.id}">Detail</button>
          <button data-update="folded" data-id="${o.id}">Fold</button>
          <button data-update="archived" data-id="${o.id}">Archive</button>
          <button data-update="released" data-id="${o.id}">Release</button>
        </div>
      </article>
    `
      )
      .join("");
  }

  canvas.querySelectorAll("button[data-open-detail]").forEach((btn) => {
    btn.addEventListener("click", () => openObjectDetail(btn.dataset.openDetail));
  });

  canvas.querySelectorAll("button[data-update]").forEach((btn) => {
    btn.addEventListener("click", () => {
      updateObjectStatus(btn.dataset.id, btn.dataset.update);
    });
  });
}

function renderMemory() {
  mountTemplate("memory", "tpl-memory");

  const tabsNode = document.getElementById("memory-tabs");
  tabsNode.innerHTML = memoryTabs
    .map((tab) => `<button data-tab="${tab}" class="${tab === state.selectedMemoryTab ? "primary" : ""}">${tab}</button>`)
    .join("");
  tabsNode.querySelectorAll("button[data-tab]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.selectedMemoryTab = btn.dataset.tab;
      render();
    });
  });

  const filtersNode = document.getElementById("memory-filters");
  filtersNode.innerHTML = emotionTags
    .map((tag) => `<button data-emotion="${tag}" class="${tag === state.selectedEmotion ? "primary" : ""}">${tag}</button>`)
    .join("");
  filtersNode.querySelectorAll("button[data-emotion]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.selectedEmotion = btn.dataset.emotion;
      render();
    });
  });

  const list = document.getElementById("memory-list");
  const rows = state.objects.filter(
    (o) =>
      o.status === state.selectedMemoryTab &&
      (state.selectedEmotion === "all" || state.selectedEmotion === o.emotion)
  );

  list.innerHTML = rows.length
    ? rows
        .map(
          (o) => `
          <article class="memory-item">
            <strong>${escapeHtml(o.title)}</strong>
            <p>${escapeHtml(o.content)}</p>
            <div class="meta">来源: chat · ${new Date(o.time).toLocaleString()}</div>
            <div class="message-actions">
              <button data-back-desk="${o.id}">Send back to desk</button>
              <button data-delete="${o.id}">Delete forever</button>
            </div>
          </article>
        `
        )
        .join("")
    : `<p class="muted">这个筛选下还没有记忆。</p>`;

  list.querySelectorAll("button[data-back-desk]").forEach((btn) => {
    btn.addEventListener("click", () => updateObjectStatus(btn.dataset.backDesk, "pinned"));
  });
  list.querySelectorAll("button[data-delete]").forEach((btn) => {
    btn.addEventListener("click", () => updateObjectStatus(btn.dataset.delete, "released"));
  });
}

function renderSettings() {
  mountTemplate("settings", "tpl-settings");

  fillSelect("tone-select", ["gentle", "calm", "playful", "reflective"], state.settings.tone);
  fillSelect(
    "memory-mode-select",
    ["ask_before_saving", "save_important_moments", "temporary_only"],
    state.settings.memoryMode
  );

  document.getElementById("tone-select").addEventListener("change", (e) => {
    state.settings.tone = e.target.value;
  });
  document.getElementById("memory-mode-select").addEventListener("change", (e) => {
    state.settings.memoryMode = e.target.value;
  });

  const autoToggle = document.getElementById("auto-suggest-toggle");
  autoToggle.checked = state.settings.autoSuggestKeep;
  autoToggle.addEventListener("change", (e) => {
    state.settings.autoSuggestKeep = e.target.checked;
  });

  const emotionToggle = document.getElementById("emotion-tag-toggle");
  emotionToggle.checked = state.settings.showEmotionTags;
  emotionToggle.addEventListener("change", (e) => {
    state.settings.showEmotionTags = e.target.checked;
    render();
  });

  document.getElementById("clear-memories").addEventListener("click", () => {
    state.objects = [];
    render();
  });
}

function sendMessage() {
  const input = document.getElementById("chat-input");
  const text = input.value.trim();
  if (!text) return;

  const emotion = inferEmotion(text);
  state.messages.push({ id: crypto.randomUUID(), role: "user", text, emotion, time: new Date() });
  state.messages.push({
    id: crypto.randomUUID(),
    role: "companion",
    text: companionReply(text),
    emotion: "comfort",
    time: new Date(),
  });
  input.value = "";
  render();
}

function handleMessageAction(action, messageId) {
  const msg = state.messages.find((m) => m.id === messageId);
  if (!msg) return;

  if (["keep", "pin", "fold"].includes(action)) {
    const object = createObjectFromMessage(msg);
    if (action === "fold") object.status = "folded";
    state.objects.unshift(object);
    state.route = "desk";
  }
  render();
}

function createObjectFromMessage(msg) {
  return {
    id: crypto.randomUUID(),
    title: msg.role === "user" ? "My thought" : "Companion moment",
    content: msg.text,
    emotion: msg.emotion,
    status: "pinned",
    sourceMessageId: msg.id,
    time: new Date(),
  };
}

function updateObjectStatus(id, status) {
  const row = state.objects.find((o) => o.id === id);
  if (!row) return;
  row.status = status;
  render();
}

function openObjectDetail(objectId) {
  const object = state.objects.find((o) => o.id === objectId);
  if (!object) return;

  const overlay = document.getElementById("overlay");
  overlay.classList.remove("hidden");
  overlay.innerHTML = `
    <div class="overlay-panel">
      <strong>${escapeHtml(object.title)}</strong>
      <p>${escapeHtml(object.content)}</p>
      <small>${object.emotion} · ${object.status} · ${new Date(object.time).toLocaleString()}</small>
      <button data-detail-action="pin">Pin to desk</button>
      <button data-detail-action="archive">Move to archive</button>
      <button data-detail-action="release" class="danger">Release</button>
      <button data-detail-action="close">Close</button>
    </div>
  `;

  overlay.querySelectorAll("button[data-detail-action]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const action = btn.dataset.detailAction;
      if (action === "pin") updateObjectStatus(object.id, "pinned");
      if (action === "archive") updateObjectStatus(object.id, "archived");
      if (action === "release") updateObjectStatus(object.id, "released");
      closeOverlay();
    });
  });
}

function closeOverlay() {
  const overlay = document.getElementById("overlay");
  overlay.classList.add("hidden");
  overlay.innerHTML = "";
}

function bindGlobalRouteButtons() {
  document.querySelectorAll("[data-route]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.route = btn.dataset.route;
      render();
    });
  });
}

function mountTemplate(targetId, templateId) {
  const target = document.getElementById(targetId);
  const tpl = document.getElementById(templateId);
  target.innerHTML = "";
  target.appendChild(tpl.content.cloneNode(true));
}

function fillSelect(id, options, selected) {
  const select = document.getElementById(id);
  select.innerHTML = options.map((option) => `<option value="${option}">${option}</option>`).join("");
  select.value = selected;
}

function inferEmotion(text) {
  const lowered = text.toLowerCase();
  if (lowered.includes("anxious") || lowered.includes("焦虑")) return "anxious";
  if (lowered.includes("thank") || lowered.includes("感谢")) return "grateful";
  if (lowered.includes("reflect") || lowered.includes("思考")) return "reflective";
  return "neutral";
}

function companionReply() {
  switch (state.settings.tone) {
    case "calm":
      return "听见你了，我们先把这件事放慢一点。";
    case "playful":
      return "收到～我在这儿，我们一起慢慢理开它 ✨";
    case "reflective":
      return "你想把哪一句留下，作为今天的锚点？";
    default:
      return "谢谢你告诉我，我会和你一起把这个时刻接住。";
  }
}

function escapeHtml(raw) {
  return raw.replace(/[&<>'"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", "'": "&#39;", '"': "&quot;" }[ch]));
}

render();
