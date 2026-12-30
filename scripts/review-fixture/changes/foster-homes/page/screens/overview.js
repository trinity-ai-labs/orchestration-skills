import { el } from "../parts/dom.js";
import { get } from "../parts/send.js";
import { may } from "../parts/session.js";
import { table } from "../parts/table.js";
import { ago, amount } from "../parts/words.js";

const tile = (count, words) => el("div", { class: "tile" }, el("strong", {}, String(count)), words);

export async function overview(box) {
  const today = await get("/overview");
  const named = animal => (may("animals.read") ? el("a", { href: `#/animals/${animal.id}` }, animal.name) : animal.name);

  box.append(
    el("h1", {}, "Today"),
    el("div", { class: "tiles" },
      tile(today.in_care, "in care"),
      tile(today.fostered, "of them in foster homes"),
      tile(today.admitted, "admitted this week"),
      tile(today.released, "released this week")),

    el("h2", {}, "Wards"),
    table("wards", [
      { name: "Ward", cell: ward => ward.name },
      { name: "Taken", number: true, cell: ward => `${ward.taken} of ${ward.beds}` },
      { name: "", cell: ward => (ward.taken >= ward.beds ? el("span", { class: "tag warn" }, "Full") : "") },
    ], today.wards),

    el("h2", {}, "Not weighed for three days"),
    today.unweighed.length
      ? el("ul", { class: "plain" }, today.unweighed.map(animal =>
        el("li", {}, named(animal), ` (${animal.species}), last weighed ${ago(animal.weighed)}`)))
      : el("p", { class: "quiet" }, "All of them have been."),

    el("h2", {}, "Running low"),
    today.short.length
      ? el("ul", { class: "plain" }, today.short.map(supply =>
        el("li", {}, `${supply.name}: ${amount(supply.amount, supply.unit)} left`)))
      : el("p", { class: "quiet" }, "Nothing is."));
}
