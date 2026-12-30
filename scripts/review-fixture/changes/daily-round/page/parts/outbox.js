// Doses and feeds are recorded where the connection is poor. Each waits on this device until the
// server has answered.

import { say, warn } from "./notice.js";
import { Refusal, send, Unreachable } from "./send.js";
import { many } from "./words.js";

const SHELF = "hollowbank.waiting";
const EVERY = 30000;
const line = document.querySelector(".waiting");
let running = null;

export function waiting() {
  return JSON.parse(localStorage.getItem(SHELF) || "[]");
}

function keep(items) {
  localStorage.setItem(SHELF, JSON.stringify(items));
  line.textContent = items.length
    ? `${many(items.length, "record")} on this device still to be sent. They go by themselves.` : "";
}

const drop = key => keep(waiting().filter(item => item.key !== key));

export function forget() {
  keep([]);
}

export function begin() {
  keep(waiting());
  setInterval(tryAgain, EVERY);
  addEventListener("online", tryAgain);
  tryAgain();
}

async function tryAgain() {
  for (const { problem } of await flush()) warn(`Something that was waiting is not recorded. ${problem.message}`);
}

// Put something down, and send it with whatever was waiting. True once the server has it,
// false while it waits; a refusal is thrown.
export async function record(path, body) {
  const item = { key: crypto.randomUUID(), path, body: { ...body, at: Math.floor(Date.now() / 1000) } };
  keep([...waiting(), item]);
  const refused = (await flush()).find(({ key }) => key === item.key);
  if (refused) throw refused.problem;
  if (waiting().some(({ key }) => key === item.key)) {
    say("There is no connection. It is kept here and sent later.");
    return false;
  }
  return true;
}

// Send what is waiting, oldest first, and give back what the server refused.
function flush() {
  running = running || sendAll().finally(() => { running = null; });
  return running;
}

async function sendAll() {
  const refused = [];
  for (let item = waiting()[0]; item; item = waiting()[0]) {
    try {
      await send(item.path, item.body, item.key);
    } catch (problem) {
      if (problem instanceof Unreachable) return refused;
      refused.push({ key: item.key, problem });
    }
    drop(item.key);
  }
  return refused;
}

// Before this device changes hands: everything has to be sent.
export async function settle() {
  await flush();
  const left = waiting().length;
  if (left) throw new Refusal(`${many(left, "record")} still to be sent from this device. Stay signed in until then.`, 409);
}
