import { weightChart } from "../parts/chart.js";
import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { choices, field } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { say, warn } from "../parts/notice.js";
import { record as putDown } from "../parts/outbox.js";
import { get, send } from "../parts/send.js";
import { may } from "../parts/session.js";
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

async function feed(animal) {
  const food = (await get("/supplies")).supplies.filter(supply => supply.kind === "Food");
  ask(`Feed ${animal.name}`, [
    field("What", choices("food", food.map(each => [each.id, `${each.name}, in ${each.unit}`]), food[0]?.id, { required: true })),
    field("How much", input("amount", { type: "number", min: 0.01, step: "any", required: true })),
  ], "Record", async given => {
    const sent = await putDown(`/animals/${animal.id}/feeds`, { food: Number(given.food), amount: given.amount });
    if (sent) go();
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
    ["Admitted", when(animal.admitted)],
    ["Left", animal.left_at && `${when(animal.left_at)}, ${animal.left_how}`],
    ["Description", animal.about],
    ["Found", animal.found_where],
    ["Finder", animal.finder_name && `${animal.finder_name}, ${animal.finder_phone}`],
  ];
  return el("dl", { class: "facts" }, pairs.filter(([, value]) => value).map(([name, value]) =>
    [el("dt", {}, name), el("dd", {}, value)]));
}

function medicines(animal, list) {
  const stop = medicine => {
    if (!confirm(`Stop ${medicine.name} for ${animal.name}?`)) return;
    send(`/medicines/${medicine.id}/stop`).then(() => go()).catch(problem => warn(problem.message));
  };
  const columns = [
    { name: "Medicine", cell: medicine => medicine.name },
    { name: "Next", cell: medicine => (medicine.next ? when(medicine.next) : "Done") },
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

function feeds(list) {
  const remove = feed => {
    if (!confirm(`Take back ${amount(feed.amount, feed.unit)} of ${feed.food}?`)) return;
    send(`/feeds/${feed.id}/remove`).then(() => go()).catch(problem => warn(problem.message));
  };
  return el("section", {},
    el("h2", {}, "Fed since yesterday"),
    list.length ? el("ul", { class: "plain" }, list.map(feed =>
      el("li", { class: "row apart" },
        el("span", {}, `${amount(feed.amount, feed.unit)} of ${feed.food}`,
          el("span", { class: "quiet" }, ` ${feed.person}, ${ago(feed.at)}`)),
        feed.removable ? button("Take back", () => remove(feed), { class: "light" }) : "")))
      : el("p", { class: "quiet" }, "Nothing."));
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
  const fed = may("feeds.read") ? (await get(`/animals/${id}/feeds`)).feeds : null;
  const its = record.animal;
  const here = !its.left_at;
  const act = (action, shown, words, what) => may(action) && shown && button(words, () =>
    Promise.resolve(what(its)).catch(problem => warn(problem.message)), { class: "light" });

  box.append(
    el("h1", {}, its.name),
    el("div", { class: "row" },
      act("weights.add", here, "Weigh", weigh),
      act("feeds.add", here, "Feed", feed),
      act("notes.add", true, "Write a note", write),
      act("animals.move", here, "Move", move),
      act("medicines.write", here, "Prescribe", prescribe),
      act("appointments.write", here, "Appointment", book),
      act("jobs.write", here, "Add a job", addJob),
      act("animals.edit", true, "Change", edit),
      act("finders", its.finder_phone, "Ring the finder", ring),
      act("animals.leave", here, "It is leaving", leave)),
    may("history") ? el("p", {}, el("a", { href: `#/animals/${id}/history` }, "Everything done so far")) : "",
    facts(its),
    ...medicines(its, record.medicines),
    el("div", { class: "halves" },
      fed ? feeds(fed) : "",
      weights(record.weights),
      record.notes ? notes(record.notes) : ""));
}
