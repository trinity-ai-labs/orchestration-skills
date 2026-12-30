import { el } from "../parts/dom.js";
import { onSend } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { say } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { may } from "../parts/session.js";
import { table } from "../parts/table.js";
import { ago, amount, many } from "../parts/words.js";

export async function supplies(box) {
  const list = (await get("/supplies")).supplies;
  const columns = [
    { name: "Supply", cell: supply => [supply.name, " ", supply.short ? el("span", { class: "tag warn" }, "Low") : ""] },
    { name: "In stock", number: true, cell: supply => amount(supply.amount, supply.unit) },
    { name: "Kind", cell: supply => supply.kind },
    { name: "Counted", cell: supply => ago(supply.counted) },
  ];
  if (may("supplies.count")) {
    columns.splice(2, 0, {
      name: "Count now",
      number: true,
      cell: supply => el("input", {
        name: supply.id, type: "number", min: 0, step: "any", "aria-label": `${supply.name}, in ${supply.unit}`,
      }),
    });
  }
  const form = el("form", {},
    el("fieldset", {}, table("supplies", columns, list)),
    may("supplies.count") && el("p", {}, el("button", { type: "submit" }, "Save the counts")));
  onSend(form, async given => {
    const counts = Object.fromEntries(Object.entries(given).filter(([, count]) => count !== ""));
    await send("/supplies/count", { counts });
    go();
    say(`${many(Object.keys(counts).length, "count")} saved.`);
  });
  box.append(
    el("h1", {}, "Supplies"),
    el("p", { class: "quiet" }, "Count what you can and leave the rest empty."),
    form);
}
