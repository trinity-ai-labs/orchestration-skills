import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { choices, field } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { person } from "../parts/session.js";
import { table } from "../parts/table.js";

function join(roles) {
  ask("Add somebody", [
    field("Name", el("input", { name: "name", required: true, maxlength: 60 }), "They sign in with it."),
    field("Role", choices("role", roles.map(role => [role, role]), roles[0])),
    field("Phone", el("input", { name: "phone", type: "tel", maxlength: 30 })),
    field("First password", el("input", { name: "password", required: true, minlength: 8 }),
      "They can change it under their own name."),
  ], "Add", async given => {
    await send("/people", given);
    go();
  });
}

function toggle(somebody) {
  if (somebody.active && !confirm(`Switch off ${somebody.name}? They are signed out at once.`)) return;
  send(`/people/${somebody.id}/${somebody.active ? "off" : "on"}`)
    .then(() => go())
    .catch(problem => warn(problem.message));
}

export async function people(box) {
  const { people: list, roles } = await get("/people");
  box.append(
    el("div", { class: "row apart" }, el("h1", {}, "People"), button("Add somebody", () => join(roles))),
    table("people", [
      { name: "Name", cell: somebody => somebody.name },
      { name: "Role", cell: somebody => somebody.role },
      { name: "Phone", cell: somebody => somebody.phone },
      {
        name: "",
        cell: somebody => (somebody.id === person().id ? "You"
          : button(somebody.active ? "Switch off" : "Switch on", () => toggle(somebody), { class: "light" })),
      },
    ], list, somebody => ({ class: somebody.active ? null : "off" })));
}
