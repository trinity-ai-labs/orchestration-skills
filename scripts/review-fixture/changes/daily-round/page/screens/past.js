import { button, el } from "../parts/dom.js";
import { warn } from "../parts/notice.js";
import { get } from "../parts/send.js";
import { when } from "../parts/words.js";

const line = event => el("li", {},
  el("strong", {}, event.person), ` ${event.words}`, el("div", { class: "quiet" }, when(event.at)));

export async function past(box, { id }) {
  const { animal, events, more } = await get(`/animals/${id}/history`);
  const list = el("ul", { class: "plain" }, events.map(line));
  let oldest = events[events.length - 1]?.id;
  const older = button("Show older", async () => {
    older.disabled = true;
    try {
      const next = await get(`/animals/${id}/history`, { before: oldest });
      list.append(...next.events.map(line));
      oldest = next.events[next.events.length - 1]?.id;
      older.hidden = !next.more;
    } catch (problem) {
      warn(problem.message);
    }
    older.disabled = false;
  }, { class: "light", hidden: !more });

  box.append(
    el("h1", {}, `Everything done for ${animal}`),
    el("p", {}, el("a", { href: `#/animals/${id}` }, `Back to ${animal}`)),
    events.length ? list : el("p", {}, "Nothing yet."),
    el("p", {}, older));
  return { refresh: async () => {} };
}
