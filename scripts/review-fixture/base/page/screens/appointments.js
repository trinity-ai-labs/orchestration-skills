import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { field } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { may } from "../parts/session.js";
import { day } from "../parts/words.js";

// Made from the animal's own screen.
export function book(animal) {
  ask(`An appointment for ${animal.name}`, [
    field("Where", el("input", { name: "place", required: true, maxlength: 120 })),
    field("What for", el("input", { name: "why", required: true, maxlength: 300 })),
    field("Day", el("input", { name: "day", type: "date", required: true })),
    field("Time", el("input", { name: "time", type: "time", required: true })),
  ], "Make it", async given => {
    await send(`/animals/${animal.id}/appointments`, given);
    location.hash = "#/appointments";
  });
}

function wentHow(appointment) {
  ask(`${appointment.animal} at ${appointment.place}`, [
    field("How it went", el("textarea", { name: "outcome", required: true, maxlength: 1000 })),
  ], "Write down", async given => {
    await send(`/appointments/${appointment.id}/outcome`, given);
    go();
  });
}

function cancel(appointment) {
  if (!confirm(`Cancel ${appointment.place} for ${appointment.animal}?`)) return;
  send(`/appointments/${appointment.id}/cancel`).then(() => go()).catch(problem => warn(problem.message));
}

const heading = appointment => el("div", {},
  el("strong", {}, `${day(appointment.day)}, ${appointment.time}`), " ",
  el("a", { href: `#/animals/${appointment.animal_id}` }, appointment.animal),
  ` (${appointment.species}) at ${appointment.place}`);

function waiting(appointment, today) {
  const over = appointment.day <= today;
  return el("li", { class: "row apart" },
    el("div", {},
      heading(appointment),
      el("div", { class: "quiet" }, `${appointment.why}. Made by ${appointment.person}.`),
      appointment.day < today ? el("span", { class: "tag warn" }, "How did it go?") : ""),
    may("appointments.write") ? el("div", { class: "row" },
      over ? button("How it went", () => wentHow(appointment)) : "",
      button("Cancel it", () => cancel(appointment), { class: "light" })) : "");
}

export async function appointments(box) {
  const { waiting: coming, past, today } = await get("/appointments");
  box.append(
    el("h1", {}, "Appointments"),
    may("appointments.write") ? el("p", { class: "quiet" }, "Make one from the animal's own page.") : "",
    coming.length ? el("ul", { class: "plain" }, coming.map(each => waiting(each, today)))
      : el("p", {}, "None is waiting."),
    el("h2", {}, "How they went"),
    past.length ? el("ul", { class: "plain" }, past.map(each => el("li", {}, heading(each), el("div", {}, each.outcome))))
      : el("p", { class: "quiet" }, "Nothing written down yet."));
}
