import { el } from "../parts/dom.js";
import { field, onSend } from "../parts/forms.js";
import * as session from "../parts/session.js";

export async function signIn(box) {
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("Name", el("input", { name: "name", autocomplete: "username", required: true })),
      field("Password", el("input", {
        name: "password", type: "password", autocomplete: "current-password", required: true,
      }))),
    el("button", { type: "submit" }, "Sign in"));
  onSend(form, given => session.signIn(given.name, given.password));
  box.append(el("h1", {}, "Hollowbank"), el("p", {}, "The day book of the rescue centre."), form);
}
