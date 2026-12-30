import { weightChart } from "../parts/chart.js";
import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { choices, field, onSend } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { say, warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { may, person } from "../parts/session.js";
import { table } from "../parts/table.js";
import { ago, amount, day, when } from "../parts/words.js";
import { book } from "./appointments.js";
import { addJob } from "./jobs.js";

const ENDINGS = ["was released", "died", "went to another centre"];
const UNITS = ["ml", "mg", "tablets", "drops"];

const input = (name, attributes) => el("input", { name, ...attributes });

function weigh(animal) {
  ask(`Weigh ${animal.name}`, [
    field("Weight in grams", input("grams", { type: "number", min: 1, step: "any", required: true })),
  ], "Record", async given => {
    await send(`/animals/${animal.id}/weights`, given);
    say("The weight is recorded.");
    go();
  });
}

function write(animal) {
  ask(`A note on ${animal.name}`, [
    field("Note", el("textarea", { name: "words", required: true, maxlength: 2000 }), "The whole staff can read it."),
  ], "Write down", async given => {
    await send(`/animals/${animal.id}/notes`, given);
    go();
  });
}

async function move(animal) {
  const { wards } = await get("/wards");
  const open = wards.filter(ward => ward.taken < ward.beds || ward.id === animal.ward_id);
  ask(`Move ${animal.name}`, [
    field("To", choices("ward", open.map(ward => [ward.id, ward.name]), animal.ward_id)),
  ], "Move", async given => {
    await send(`/animals/${animal.id}/move`, { ward: Number(given.ward) });
    go();
  });
}

function back(animal) {
  ask(`${animal.name} is back`, [
    field("Weight in grams", input("grams", { type: "number", min: 1, step: "any", required: true }),
      "On the centre's own scales."),
  ], "Record", async given => {
    await send(`/animals/${animal.id}/back`, given);
    say(`${animal.name} is in its ward again.`);
    go();
  });
}

function leave(animal) {
  ask(`${animal.name} is leaving`, [
    field("What happened", choices("how", ENDINGS.map(how => [how, `It ${how}`]), ENDINGS[0]),
      "Its bed will be free and its medicines stop."),
  ], "Record", async given => {
    await send(`/animals/${animal.id}/leave`, given);
    go();
  });
}

function edit(animal) {
  const own = [
    field("Name", input("name", { value: animal.name, required: true, maxlength: 60 })),
    field("Species", input("species", { value: animal.species, required: true, maxlength: 60 })),
    field("Description", el("textarea", { name: "about", maxlength: 1000 }, animal.about)),
    field("Found where", input("found_where", { value: animal.found_where, maxlength: 200 })),
  ];
  const finder = may("finders") ? [
    field("Finder's name", input("finder_name", { value: animal.finder_name, maxlength: 100 })),
    field("Finder's phone", input("finder_phone", { value: animal.finder_phone, type: "tel", maxlength: 30 })),
  ] : [];
  ask(`Change ${animal.name}'s record`, [...own, ...finder], "Save", async given => {
    await send(`/animals/${animal.id}/edit`, { ...given, revision: animal.revision });
    go();
  });
}

function prescribe(animal) {
  ask(`A medicine for ${animal.name}`, [
    field("Medicine", input("name", { required: true, maxlength: 100 })),
    field("Amount", input("amount", { type: "number", min: 0.01, step: "any", required: true })),
    field("Unit", choices("unit", UNITS.map(unit => [unit, unit]), UNITS[0])),
    field("When", input("times", { required: true, placeholder: "08:00, 20:00" }), "Times of day, with commas between."),
    field("Batch", input("batch", { maxlength: 40 })),
    field("Last day", input("until", { type: "date" }), "Leave empty for no end."),
  ], "Prescribe", async given => {
    await send(`/animals/${animal.id}/medicines`, given);
    go();
  });
}

async function ring(animal) {
  const { calls } = await get(`/animals/${animal.id}/calls`);
  ask(`Ring about ${animal.name}`, [
    el("p", {}, `${animal.finder_name || "The finder"}: `, el("a", { href: `tel:${animal.finder_phone}` }, animal.finder_phone)),
    el("ul", { class: "plain" }, calls.map(call => el("li", {}, `${call.person} ${call.words}, ${ago(call.at)}`))),
    field("What was said", el("textarea", { name: "said", required: true, maxlength: 500 })),
  ], "Record the call", given => send(`/animals/${animal.id}/calls`, given));
}

function facts(animal) {
  const pairs = [
    ["Species", animal.species],
    ["Ward", animal.ward],
    ["With", animal.placement && `${animal.placement.person}, until ${day(animal.placement.until)}`],
    ["Admitted", when(animal.admitted)],
    ["Left", animal.left_at && `${when(animal.left_at)}, ${animal.left_how}`],
    ["Description", animal.about],
    ["Found", animal.found_where],
    ["Finder", animal.finder_name && `${animal.finder_name}, ${animal.finder_phone}`],
  ];
  return el("dl", { class: "facts" }, pairs.filter(([, value]) => value).map(([name, value]) =>
    [el("dt", {}, name), el("dd", {}, value)]));
}

// "2024-05-03" for the day two weeks from now, by this browser's calendar.
function inTwoWeeks() {
  const date = new Date();
  date.setDate(date.getDate() + 14);
  return new Date(date - date.getTimezoneOffset() * 60000).toISOString().slice(0, 10);
}

function fostering(animal, fosterers) {
  const free = fosterers.filter(fosterer => fosterer.out < fosterer.room);
  if (!free.length) return [el("h2", {}, "Foster home"), el("p", { class: "quiet" }, "Nobody has room just now.")];
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("Place it with", choices("person", free.map(fosterer =>
        [fosterer.id, `${fosterer.name}, room for ${fosterer.room - fosterer.out}`]), free[0].id)),
      field("Until", input("until", { type: "date", value: inTwoWeeks(), required: true })),
      field("What they should know", el("textarea", { name: "note", maxlength: 500 }))),
    el("button", { type: "submit" }, "Place it"));
  onSend(form, async given => {
    await send(`/animals/${animal.id}/place`, { ...given, person: Number(given.person) });
    say(`${animal.name} is placed.`);
    go();
  });
  return [el("h2", {}, "Foster home"), form];
}

function medicines(animal, list) {
  const stop = medicine => {
    if (!confirm(`Stop ${medicine.name} for ${animal.name}?`)) return;
    send(`/medicines/${medicine.id}/stop`).then(() => go()).catch(problem => warn(problem.message));
  };
  const columns = [
    { name: "Medicine", cell: medicine => medicine.name },
    { name: "At", cell: medicine => medicine.times.join(", ") },
    { name: "Amount", cell: medicine => amount(medicine.amount, medicine.unit) },
    { name: "Batch", cell: medicine => medicine.batch },
    { name: "Until", cell: medicine => (medicine.until ? day(medicine.until) : "No end") },
  ];
  if (may("medicines.write")) {
    columns.push({ name: "", cell: medicine => button("Stop", () => stop(medicine), { class: "light" }) });
  }
  return [
    el("h2", {}, "Medicines"),
    list.length ? table("medicines", columns, list) : el("p", { class: "quiet" }, "None."),
  ];
}

function weights(list) {
  return el("section", {},
    el("h2", {}, "Weight"),
    list.length > 1 ? weightChart(list) : "",
    table("weights", [
      { name: "Weight", number: true, cell: weight => amount(weight.grams, "g") },
      { name: "When", cell: weight => when(weight.at) },
      { name: "By", cell: weight => weight.person },
    ], list.slice(0, 8)));
}

function notes(list) {
  return el("section", {},
    el("h2", {}, "Notes"),
    list.length ? el("ul", { class: "plain" }, list.map(note =>
      el("li", {}, note.words, el("div", { class: "quiet" }, `${note.person}, ${ago(note.at)}`))))
      : el("p", { class: "quiet" }, "None yet."));
}

export async function animal(box, { id }) {
  const record = await get(`/animals/${id}`);
  const its = record.animal;
  const here = !its.left_at;
  const placed = its.placement;
  const homes = here && !placed && may("place") ? (await get("/fosterers")).fosterers : null;
  const act = (action, shown, words, what) => may(action) && shown && button(words, () =>
    Promise.resolve(what(its)).catch(problem => warn(problem.message)), { class: "light" });

  box.append(
    el("h1", {}, its.name),
    el("div", { class: "row" },
      act("weights.add", here, "Weigh", weigh),
      act("notes.add", true, "Write a note", write),
      act("animals.move", here && !placed, "Move", move),
      act("place", placed, "It is back", back),
      act("medicines.write", here, "Prescribe", prescribe),
      act("appointments.write", here, "Appointment", book),
      act("jobs.write", here, "Add a job", addJob),
      act("animals.edit", true, "Change", edit),
      act("finders", its.finder_phone, "Ring the finder", ring),
      act("animals.leave", here, "It is leaving", leave)),
    facts(its),
    placed && may("messages") ? el("p", {}, el("a", { href: `#/messages/${placed.id}` },
      placed.person_id === person().id ? "Messages with the centre" : `Messages with ${placed.person}`)) : "",
    ...medicines(its, record.medicines),
    el("div", { class: "halves" },
      weights(record.weights),
      record.notes ? notes(record.notes) : ""),
    ...(homes ? fostering(its, homes) : []));
}
