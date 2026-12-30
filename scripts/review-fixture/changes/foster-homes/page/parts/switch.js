import { ask } from "./dialog.js";
import { el } from "./dom.js";
import { choices, field } from "./forms.js";
import { get, send } from "./send.js";

// On a tablet that goes from hand to hand: the next one goes on under their own name.
export async function someoneElse() {
  const { people } = await get("/switch");
  ask("Who has the tablet now?", [
    field("Name", choices("person", people.map(person => [person.id, person.name]), people[0]?.id, { required: true })),
    field("PIN", el("input", {
      name: "pin", type: "password", inputmode: "numeric", pattern: "[0-9]{4}", maxlength: 4,
      autocomplete: "off", required: true,
    })),
  ], "Go on", async given => {
    await send("/switch", { person: Number(given.person), pin: given.pin });
    location.reload();
  });
}
