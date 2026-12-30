import { button, el } from "../parts/dom.js";
import { field, onSend } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { say, warn } from "../parts/notice.js";
import { send } from "../parts/send.js";
import { may, person, start } from "../parts/session.js";

function details() {
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("Phone", el("input", { name: "phone", type: "tel", value: person().phone, maxlength: 30 }))),
    el("button", { type: "submit" }, "Save"));
  return onSend(form, async given => {
    await send("/mine", given);
    await start();
    go();
    say("Saved.");
  });
}

function password() {
  const secret = (name, autocomplete) => el("input", {
    name, type: "password", autocomplete, required: true, minlength: name === "password" ? 8 : null,
  });
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("Old password", secret("old", "current-password")),
      field("New password", secret("password", "new-password"), "At least 8 letters.")),
    el("button", { type: "submit" }, "Change the password"));
  return onSend(form, async given => {
    await send("/mine/password", given);
    say("Your password is changed, and you are signed out everywhere else.");
  });
}

function pin() {
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("New PIN", el("input", {
        name: "pin", type: "password", inputmode: "numeric", pattern: "[0-9]{4}", maxlength: 4,
        autocomplete: "off", required: true,
      }), "Four digits, to go on under your own name on a centre tablet.")),
    el("button", { type: "submit" }, "Set the PIN"));
  return onSend(form, async given => {
    await send("/pin", given);
    say("Your PIN is set.");
  });
}

async function handOut() {
  if (!confirm("Turn this browser into a centre tablet? Whoever holds it can go on under their own name.")) return;
  await send("/tablets");
  location.hash = "";
  location.reload();
}

async function hang() {
  if (!confirm("Turn this browser into a wall screen? You are no longer signed in on it yourself.")) return;
  await send("/screens");
  location.hash = "";
  location.reload();
}

export async function mine(box) {
  box.append(
    el("h1", {}, person().name),
    el("p", { class: "quiet" }, person().role),
    details(),
    el("h2", {}, "Password"),
    password());
  if (may("pin")) box.append(el("h2", {}, "PIN"), pin());
  if (may("tablets")) {
    box.append(
      el("h2", {}, "Centre tablet"),
      el("p", {}, "For the wards: it goes from hand to hand, and everybody uses it under their own name."),
      button("Make this browser a centre tablet", () => handOut().catch(problem => warn(problem.message)), { class: "light" }));
  }
  if (may("screens")) {
    box.append(
      el("h2", {}, "Wall screen"),
      el("p", {}, "For the hallway: it stays signed in and shows how the centre stands."),
      button("Make this browser a wall screen", () => hang().catch(problem => warn(problem.message)), { class: "light" }));
  }
}
