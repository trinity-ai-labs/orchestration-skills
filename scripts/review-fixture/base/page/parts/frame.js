// Show the screen the address names, and read it again every so often.

import { isAsking } from "./dialog.js";
import { el } from "./dom.js";
import { quiet, warn } from "./notice.js";
import { Refusal, Unreachable } from "./send.js";

const EVERY = 10000;
const view = document.querySelector("#view");
let screens = [];
let shown = null;
let visit = 0;
let drawing = false;
let cut = false;

export function begin(all) {
  screens = all;
  addEventListener("hashchange", () => go());
  setInterval(again, EVERY);
  return go();
}

// The screen for the address, with the numbers in its path and the values after its "?".
function find() {
  const [path, query] = (location.hash.slice(1) || screens[0].path).split("?");
  for (const screen of screens) {
    const names = [];
    const shape = screen.path.replace(/:(\w+)/g, (_, name) => (names.push(name), "(\\d+)"));
    const match = path.match(new RegExp(`^${shape}$`));
    if (match) {
      const numbers = Object.fromEntries(names.map((name, index) => [name, Number(match[index + 1])]));
      return { screen, path, values: { ...Object.fromEntries(new URLSearchParams(query)), ...numbers } };
    }
  }
  return null;
}

// A screen may give back a `refresh` of its own, which leaves alone whatever can be typed in.
// Draw the screen beside the one that shows, and swap them once it is ready. A slower
// visit that finishes after a newer one has begun is dropped.
export async function go({ refreshing = false } = {}) {
  const mine = ++visit;
  const found = find();
  const box = el("div", {});
  let next = null;
  drawing = true;
  try {
    if (!found) throw new Refusal("There is no such page.", 404);
    next = await found.screen.draw(box, found.values);
    if (mine === visit) backAgain();
  } catch (problem) {
    if (mine !== visit) return;
    if (!(problem instanceof Refusal || problem instanceof Unreachable)) console.error(problem);
    if (!(problem instanceof Refusal)) {
      lost(problem);
      if (shown === location.hash) return;
    }
    box.replaceChildren(el("h1", {}, "Nothing to show"), el("p", {}, problem.message));
  } finally {
    if (mine === visit) drawing = false;
  }
  if (mine !== visit || (refreshing && (midway() || isAsking()))) return;
  swap(box, refreshing);
  shown = location.hash;
  view.refresh = next && next.refresh;
  mark(found);
}

function swap(box, refreshing) {
  const place = refreshing ? held() : null;
  view.replaceChildren(box);
  if (place !== null) reachable()[place]?.focus({ preventScroll: true });
  if (!refreshing) scrollTo(0, 0);
}

const reachable = () => [...view.querySelectorAll("a, button, input, select, textarea")];

// Which of the things on the screen the keyboard is on.
function held() {
  const at = reachable().indexOf(document.activeElement);
  return at < 0 ? null : at;
}

// Whether somebody is part-way through filling something in.
function midway() {
  return [...view.querySelectorAll("input, textarea")].some(input => input.value !== input.defaultValue);
}

async function again() {
  if (drawing || document.hidden || isAsking()) return;
  if (!view.refresh) return midway() ? null : go({ refreshing: true });
  try {
    await view.refresh();
    backAgain();
  } catch (problem) {
    if (!(problem instanceof Refusal)) lost(problem);
  }
}

function lost(problem) {
  cut = true;
  warn(problem.message + (shown === null ? "" : " This is what was last read."));
}

function backAgain() {
  if (cut) quiet();
  cut = false;
}

function mark(found) {
  for (const link of document.querySelectorAll("nav a")) {
    const its = link.getAttribute("href").slice(1);
    const here = found && (found.path === its || found.path.startsWith(its + "/"));
    if (here) link.setAttribute("aria-current", "page");
    else link.removeAttribute("aria-current");
  }
}
