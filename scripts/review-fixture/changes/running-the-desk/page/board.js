import { send } from "./send.js";

const EVERY = 3000;

const list = document.querySelector("#reports");
const notice = document.querySelector("#notice");
const known = new Map();
const actions = [];
const watchers = [];
let asked = 0;

export let me = null;

/**
 * Offer a button on every report it applies to:
 * { name, when(report), label(report), run(report) }
 */
export function offer(action) {
  actions.push(action);
}

/** Call back with the reports each time they are read. */
export function watch(watcher) {
  watchers.push(watcher);
}

/** A report by its number. */
export function find(id) {
  return known.get(id);
}

export function tell(message) {
  notice.textContent = message;
}

function element(tag, text, className = "") {
  return Object.assign(document.createElement(tag), { textContent: text, className });
}

function draw(report) {
  const row = document.createElement("li");
  row.dataset.id = report.id;
  row.dataset.revision = report.revision;
  const title = element("h3", report.title);
  if (report.urgent) title.append(element("span", "urgent", "badge urgent"));
  if (report.private) title.append(element("span", "private", "badge"));
  if (report.state !== "open") title.append(element("span", report.state, "badge"));
  const facts = [
    `${report.filed_by}, ${report.flat}`,
    report.kind_label,
    `due ${report.due_on}`,
    report.held_by ? `with ${report.held_by}` : "with nobody yet",
  ];
  row.append(title, element("p", report.detail), element("p", facts.join(" · "), "facts"));
  for (const action of actions) {
    if (!action.when(report)) continue;
    const button = element("button", action.label(report));
    button.dataset.action = action.name;
    row.append(button);
  }
  return row;
}

function show(reports) {
  known.clear();
  for (const report of reports) known.set(report.id, report);
  const rows = new Map();
  for (const row of [...list.children]) {
    const report = known.get(Number(row.dataset.id));
    if (report && row.dataset.revision === String(report.revision)) rows.set(report.id, row);
    else row.remove();
  }
  reports.forEach((report, place) => {
    const row = rows.get(report.id) ?? draw(report);
    if (list.children[place] !== row) list.insertBefore(row, list.children[place] ?? null);
  });
}

/** Read the reports again and show them. */
export async function refresh() {
  const turn = ++asked;
  const reports = await send("GET", "/reports");
  if (turn !== asked) return;
  show(reports);
  await Promise.all(watchers.map((watcher) => watcher(reports)));
}

list.addEventListener("click", async (event) => {
  const button = event.target.closest("button[data-action]");
  if (!button) return;
  const action = actions.find(({ name }) => name === button.dataset.action);
  const report = find(Number(button.closest("li").dataset.id));
  tell("");
  button.disabled = true;
  try {
    await action.run(report);
    await refresh();
  } catch (error) {
    tell(error.message);
  } finally {
    button.disabled = false;
  }
});

/** Show the board to somebody, and keep it up to date. */
export async function start(person) {
  me = person;
  let lost = false;
  for (;;) {
    try {
      await refresh();
      if (lost) tell("");
      lost = false;
    } catch (error) {
      if (error.status === 401) return location.reload();
      lost = true;
      tell(error.message);
    }
    await new Promise((resolve) => setTimeout(resolve, EVERY));
  }
}
