import { button, el } from "../parts/dom.js";
import { warn } from "../parts/notice.js";
import { get } from "../parts/send.js";
import { when } from "../parts/words.js";

const line = event => el("li", { "data-id": event.id },
  el("strong", {}, event.person), " ",
  event.animal ? [el("a", { href: `#/animals/${event.animal_id}` }, event.animal), ": "] : "",
  event.words, el("div", { class: "quiet" }, when(event.at)));

export async function activity(box) {
  const { events, more } = await get("/activity");
  const list = el("ul", { class: "plain" }, events.map(line));
  const older = button("Show older", async () => {
    older.disabled = true;
    try {
      const next = await get("/activity", { before: list.lastElementChild.dataset.id });
      list.append(...next.events.map(line));
      older.hidden = !next.more;
    } catch (problem) {
      warn(problem.message);
    }
    older.disabled = false;
  }, { class: "light", hidden: !more });

  box.append(el("h1", {}, "Activity"), list, el("p", {}, older));
  return {
    refresh: async () => {
      const newest = () => Number(list.firstElementChild?.dataset.id || 0);
      const next = await get("/activity", { after: newest() });
      list.prepend(...next.events.filter(event => event.id > newest()).map(line));
    },
  };
}
