import { el } from "../parts/dom.js";
import { get } from "../parts/send.js";
import { table } from "../parts/table.js";
import { ago, day, many } from "../parts/words.js";

export async function fosterers(box) {
  const { fosterers: list, placements } = await get("/fosterers");
  box.append(
    el("h1", {}, "Foster homes"),
    placements.length ? table("placements", [
      { name: "Animal", cell: placement => el("a", { href: `#/animals/${placement.animal_id}` }, placement.animal) },
      { name: "With", cell: placement => placement.person },
      { name: "Until", cell: placement => day(placement.until) },
      { name: "Went", cell: placement => ago(placement.placed) },
      { name: "What they should know", cell: placement => placement.note },
      { name: "", cell: placement => el("a", { href: `#/messages/${placement.id}` }, "Messages") },
    ], placements) : el("p", {}, "No animal is in a foster home."),

    el("h2", {}, "Fosterers"),
    table("fosterers", [
      { name: "Name", cell: fosterer => fosterer.name },
      { name: "Phone", cell: fosterer => el("a", { href: `tel:${fosterer.phone}` }, fosterer.phone) },
      { name: "Has", number: true, cell: fosterer => many(fosterer.out, "animal") },
      { name: "Room for", number: true, cell: fosterer => String(Math.max(0, fosterer.room - fosterer.out)) },
    ], list));
}
