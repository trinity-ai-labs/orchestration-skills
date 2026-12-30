import { button, el } from "../parts/dom.js";
import { go } from "../parts/frame.js";
import { warn } from "../parts/notice.js";
import { record, waiting } from "../parts/outbox.js";
import { get, send } from "../parts/send.js";
import { may, person } from "../parts/session.js";
import { table } from "../parts/table.js";
import { amount, many, when } from "../parts/words.js";

const LATE = 60 * 60;
const EARLY = 60 * 60;

const names = dose => ({ medicine: dose.medicine_id, day: dose.day, time: dose.time });

const isWaiting = dose => waiting().some(({ path, body }) =>
  path === "/doses" && body.medicine === dose.medicine_id && body.day === dose.day && body.time === dose.time);

async function give(dose, cell) {
  cell.replaceChildren(`${person().name}, just now`);
  try {
    if (!(await record("/doses", names(dose)))) return cell.replaceChildren("Waiting to be sent");
  } catch (problem) {
    warn(problem.message);
  }
  return go();
}

function takeBack(dose) {
  if (!confirm(`Did ${dose.animal} not get the ${dose.time} dose after all?`)) return;
  send("/doses/back", names(dose)).then(() => go()).catch(problem => warn(problem.message));
}

function state(dose) {
  const now = Date.now() / 1000;
  const cell = el("div", { class: "row" });
  if (isWaiting(dose)) {
    cell.append("Waiting to be sent");
  } else if (dose.given) {
    const own = may("doses.give") && dose.given.person_id === person().id;
    cell.append(`${dose.given.person}, ${when(dose.given.at)}`);
    if (own && new Date(dose.given.at * 1000).toDateString() === new Date().toDateString()) {
      cell.append(button("Take back", () => takeBack(dose), { class: "light" }));
    }
  } else {
    if (dose.due < now - LATE) cell.append(el("span", { class: "tag bad" }, "Late"));
    if (may("doses.give") && dose.due <= now + EARLY) cell.append(button("Given", () => give(dose, cell)));
    if (dose.due > now + EARLY) cell.append(el("span", { class: "quiet" }, "Later"));
  }
  return cell;
}

const doses = (list, time) => table("round", [
  { name: "Time", cell: time },
  { name: "Animal", cell: dose => el("a", { href: `#/animals/${dose.animal_id}` }, dose.animal) },
  { name: "Medicine", cell: dose => [dose.medicine, el("div", { class: "quiet" }, amount(dose.amount, dose.unit))] },
  { name: "Given", cell: state },
], list, dose => ({ class: dose.given ? "off" : null }));

export async function round(box) {
  const { missed, doses: today } = await get("/round");
  const wards = [...new Set(today.map(dose => dose.ward))];
  const left = today.filter(dose => !dose.given).length;

  box.append(
    el("h1", {}, "Round"),
    el("p", { class: "quiet" }, left ? `${many(left, "dose")} left today.` : "Everything for today is given."),
    missed.length ? el("section", { class: "missed" },
      el("h2", {}, "Not recorded yesterday"), doses(missed, dose => `Yesterday, ${dose.time}`)) : "",
    ...wards.map(ward => el("section", {},
      el("h2", {}, ward),
      doses(today.filter(dose => dose.ward === ward).sort((one, other) => one.due - other.due), dose => dose.time))));
}
