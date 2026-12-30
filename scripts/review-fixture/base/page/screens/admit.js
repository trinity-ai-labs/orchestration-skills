import { el } from "../parts/dom.js";
import { choices, field, onSend } from "../parts/forms.js";
import { say } from "../parts/notice.js";
import { get, send } from "../parts/send.js";

export async function admit(box) {
  const { wards } = await get("/wards");
  const free = wards.filter(ward => ward.taken < ward.beds);
  const form = el("form", { class: "narrow" },
    el("fieldset", {},
      field("Name", el("input", { name: "name", required: true, maxlength: 60 })),
      field("Species", el("input", { name: "species", required: true, maxlength: 60 })),
      field("Weight in grams", el("input", { name: "grams", type: "number", min: 1, step: "any", required: true })),
      field("Ward", choices("ward", free.map(ward =>
        [ward.id, `${ward.name}, ${ward.beds - ward.taken} free`]), free[0]?.id, { required: true })),
      field("Description", el("textarea", { name: "about", maxlength: 1000 })),
      field("Found where", el("input", { name: "found_where", maxlength: 200 })),
      field("Finder's name", el("input", { name: "finder_name", maxlength: 100 }), "Only coordinators see this afterwards."),
      field("Finder's phone", el("input", { name: "finder_phone", type: "tel", maxlength: 30 }))),
    el("button", { type: "submit" }, "Admit"));

  onSend(form, async given => {
    const { id } = await send("/animals", { ...given, ward: Number(given.ward) });
    location.hash = `#/animals/${id}`;
    say(`${given.name} is in.`);
  });
  box.append(el("h1", {}, "Admit an animal"), form);
  return { refresh: async () => {} };
}
