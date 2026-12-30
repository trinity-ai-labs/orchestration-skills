import { button, el } from "../parts/dom.js";
import { choices, field } from "../parts/forms.js";
import { get } from "../parts/send.js";
import { may } from "../parts/session.js";
import { table } from "../parts/table.js";
import { ago, amount, many } from "../parts/words.js";

// The filters live in the address, so a list can be sent to a colleague and gone back to.
function address(values) {
  const given = Object.entries(values).filter(([, value]) => value);
  return "#/animals" + (given.length ? "?" + new URLSearchParams(given) : "");
}

function filters(values, wards) {
  const form = el("form", {
    class: "filters",
    role: "search",
    onsubmit: event => {
      event.preventDefault();
      location.hash = address(Object.fromEntries(new FormData(form)));
    },
    onchange: event => {
      if (event.target.matches("select")) form.requestSubmit();
    },
  },
  field("Find", el("input", { name: "q", type: "search", value: values.q || "", placeholder: "Name, species or place" })),
  wards.length > 0 && field("Ward", choices("ward", [["", "All"], ...wards.map(ward => [ward.id, ward.name])], values.ward || "")),
  field("Show", choices("state", [["", "In care"], ["left", "Left"]], values.state || "")),
  field("Order", choices("order", [["", "Newest first"], ["name", "Name"], ["ward", "Ward"]], values.order || "")),
  el("button", { type: "submit", class: "light" }, "Find"));
  return form;
}

function pages(values, list) {
  if (list.pages === 1) return null;
  const turn = (words, page) => button(words, () => { location.hash = address({ ...values, page }); }, {
    class: "light", disabled: page < 1 || page > list.pages,
  });
  return el("div", { class: "pages" },
    turn("Previous", list.page - 1), `Page ${list.page} of ${list.pages}`, turn("Next", list.page + 1));
}

const where = animal => (animal.fosterer ? `With ${animal.fosterer}` : animal.ward);

export async function animals(box, values) {
  const [list, { wards }] = await Promise.all([
    get("/animals", values),
    may("wards.read") ? get("/wards") : { wards: [] },
  ]);
  const left = values.state === "left";

  box.append(
    el("div", { class: "row apart" },
      el("h1", {}, "Animals"),
      may("animals.admit") && el("a", { href: "#/animals/new" }, "Admit an animal")),
    filters(values, wards),
    list.animals.length ? table("animals", [
      { name: "Name", cell: animal => el("a", { href: `#/animals/${animal.id}` }, animal.name) },
      { name: "Species", cell: animal => animal.species },
      { name: left ? "What happened" : "Where", cell: animal => (left ? animal.left_how : where(animal)) },
      { name: "Weight", number: true, cell: animal => (animal.grams ? amount(animal.grams, "g") : "") },
      { name: left ? "Left" : "Admitted", cell: animal => ago(left ? animal.left_at : animal.admitted) },
    ], list.animals) : el("p", {}, "No animal matches."),
    el("p", { class: "quiet" }, many(list.count, "animal")),
    pages(values, list) || "");
}
