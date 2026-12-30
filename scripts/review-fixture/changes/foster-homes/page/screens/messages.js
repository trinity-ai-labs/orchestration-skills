import { el } from "../parts/dom.js";
import { onSend } from "../parts/forms.js";
import { get, send } from "../parts/send.js";
import { ago, day, when } from "../parts/words.js";

const first = words => (words.length > 90 ? words.slice(0, 90) + "…" : words);

export async function messages(box) {
  const { placements } = await get("/messages");
  box.append(
    el("h1", {}, "Messages"),
    placements.length ? el("ul", { class: "plain" }, placements.map(({ id, animal, person, ended, last }) =>
      el("li", {},
        el("a", { href: `#/messages/${id}` }, `${animal}, with ${person}`),
        ended ? el("span", { class: "quiet" }, ` back ${ago(ended)}`) : "",
        el("div", { class: "quiet" }, last ? `${last.person}: ${first(last.words)}` : "Nothing written yet."))))
      : el("p", {}, "There is a conversation for each animal in a foster home. None is yours yet."));
}

export async function conversation(box, { id }) {
  const { placement, messages: written } = await get(`/messages/${id}`);
  const list = el("ol", { class: "talk" });
  const newest = () => Number(list.lastElementChild?.dataset.id || 0);

  const add = messages => {
    for (const message of messages) {
      if (message.id <= newest()) continue;
      list.append(el("li", { "data-id": message.id, class: message.mine ? "mine" : null },
        el("p", {}, message.words),
        el("div", { class: "quiet" }, `${message.person}, ${when(message.at)}`)));
    }
  };
  const refresh = async () => add((await get(`/messages/${id}`, { after: newest() })).messages);
  add(written);

  box.append(
    el("h1", {}, `${placement.animal}, with ${placement.person}`),
    el("p", { class: "quiet" }, placement.ended ? `Back since ${when(placement.ended)}.` : `Until ${day(placement.until)}.`),
    list);
  if (placement.ended) {
    box.append(el("p", {}, "This conversation is closed."));
    return { refresh };
  }

  const form = el("form", { class: "say" },
    el("textarea", { name: "words", "aria-label": "Your message", required: true, maxlength: 2000 }),
    el("button", { type: "submit" }, "Send"));
  onSend(form, async given => {
    await send(`/messages/${id}`, given);
    refresh().catch(() => {});
  });
  box.append(form);
  return { refresh };
}
