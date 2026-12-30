import { button, el } from "../parts/dom.js";
import { choices, field, onSend } from "../parts/forms.js";
import { ask } from "../parts/dialog.js";
import { go } from "../parts/frame.js";
import { say, warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { day } from "../parts/words.js";

const days = cover => (cover.first === cover.last ? day(cover.first) : `${day(cover.first)} to ${day(cover.last)}`);

function askFor(others) {
  ask("Ask somebody to cover", [
    field("Who", choices("cover", others.map(other => [other.id, other.name]), others[0]?.id, { required: true })),
    field("First day", el("input", { name: "first", type: "date", required: true })),
    field("Last day", el("input", { name: "last", type: "date", required: true })),
  ], "Save", async given => {
    await send("/covers", { ...given, cover: Number(given.cover) });
    go();
  });
}

function end(cover) {
  if (!confirm(`Is ${cover.cover} no longer covering for you?`)) return;
  send(`/covers/${cover.id}/end`).then(() => go()).catch(problem => warn(problem.message));
}

function roomForm(room) {
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("Animals you have room for", el("input", {
        name: "room", type: "number", min: 0, max: 20, value: room, required: true,
      }), "Those you have now count.")),
    el("button", { type: "submit" }, "Save"));
  return onSend(form, async given => {
    await send("/room", given);
    go();
    say("Saved.");
  });
}

export async function cover(box) {
  const { room, for_me: forMe, by_me: byMe, others } = await get("/covers");
  box.append(
    el("h1", {}, "Cover"),
    el("p", {}, "Whoever covers for you sees and weighs the animals you have at home, and has their conversations, "
      + "for those days."),
    button("Ask somebody to cover", () => askFor(others)),

    el("h2", {}, "For you"),
    forMe.length ? el("ul", { class: "plain" }, forMe.map(each =>
      el("li", { class: "row apart" }, `${each.cover}, ${days(each)}`, button("End it", () => end(each), { class: "light" }))))
      : el("p", { class: "quiet" }, "Nobody is covering for you."),

    el("h2", {}, "By you"),
    byMe.length ? el("ul", { class: "plain" }, byMe.map(each => el("li", {}, `For ${each.person}, ${days(each)}`)))
      : el("p", { class: "quiet" }, "You are covering for nobody."),

    el("h2", {}, "Room"),
    roomForm(room));
}
