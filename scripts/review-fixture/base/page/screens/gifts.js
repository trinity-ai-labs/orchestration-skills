import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { choices, field } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { table } from "../parts/table.js";
import { ago, amount, many } from "../parts/words.js";

const pounds = value => value.toLocaleString("en-GB", { style: "currency", currency: "GBP" });

const giver = () => [
  field("Who gave it", el("input", { name: "giver", required: true, maxlength: 100 })),
  field("How to reach them", el("input", { name: "reach", maxlength: 200 }), "To thank them. Leave empty if they would rather not say."),
];

function money() {
  ask("A gift of money", [
    ...giver(),
    field("Pounds", el("input", { name: "pounds", type: "number", min: 0.01, step: 0.01, required: true })),
  ], "Record", async given => {
    await send("/gifts/money", given);
    go();
  });
}

async function goods() {
  const { supplies } = await get("/supplies");
  ask("Something for the store room", [
    ...giver(),
    field("What", choices("supply", supplies.map(each => [each.id, `${each.name}, in ${each.unit}`]), supplies[0]?.id)),
    field("How much", el("input", { name: "amount", type: "number", min: 0.01, step: "any", required: true }),
      "It is added to the stock."),
  ], "Record", async given => {
    await send("/gifts/goods", { ...given, supply: Number(given.supply) });
    go();
  });
}

const thank = gift => send(`/gifts/${gift.id}/thanked`).then(() => go()).catch(problem => warn(problem.message));

export async function gifts(box, values) {
  const list = await get("/gifts", { page: values.page });
  const turn = (words, page) => (page < 1 || page > list.pages ? "" : el("a", { href: `#/gifts?page=${page}` }, words));

  box.append(
    el("div", { class: "row apart" },
      el("h1", {}, "Gifts"),
      el("div", { class: "row" },
        button("Money", money),
        button("Something for the store room", () => goods().catch(problem => warn(problem.message))))),
    el("p", {}, `${pounds(list.this_year)} this year. ${list.unthanked
      ? `${many(list.unthanked, "gift")} still to be thanked for.` : "Everybody has been thanked."}`),
    list.gifts.length ? table("gifts", [
      { name: "From", cell: gift => [gift.giver, el("div", { class: "quiet" }, gift.reach)] },
      { name: "Gift", cell: gift => (gift.pounds ? pounds(gift.pounds) : `${gift.supply}, ${amount(gift.amount, gift.unit)}`) },
      { name: "When", cell: gift => ago(gift.at) },
      {
        name: "Thanked",
        cell: gift => (gift.thanked ? `By ${gift.thanker}`
          : button("Thanked", () => thank(gift), { class: "light", "aria-label": `${gift.giver} has been thanked` })),
      },
    ], list.gifts) : el("p", {}, "None yet."),
    el("div", { class: "pages" }, turn("Newer", list.page - 1), turn("Older", list.page + 1)));
}
