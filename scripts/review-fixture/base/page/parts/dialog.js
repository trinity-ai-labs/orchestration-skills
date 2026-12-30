import { button, el } from "./dom.js";
import { onSend } from "./forms.js";

// Ask for a few things in a dialog. It closes once `work` has sent them.
export function ask(title, fields, words, work) {
  const dialog = el("dialog", { "aria-label": title, onclose: () => dialog.remove() });
  const form = el("form", {},
    el("h2", {}, title),
    el("fieldset", {}, fields),
    el("div", { class: "row" },
      el("button", { type: "submit" }, words),
      button("Cancel", () => dialog.close(), { class: "light" })));
  onSend(form, async given => {
    await work(given);
    dialog.close();
  });
  dialog.append(form);
  document.body.append(dialog);
  dialog.showModal();
}

export function isAsking() {
  return document.querySelector("dialog[open]") !== null;
}
