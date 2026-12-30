import { me, offer } from "./board.js";
import { send } from "./send.js";

offer({
  name: "take",
  when: (report) => me.desk && report.state === "open" && !report.holder_id,
  label: () => "Take it",
  run: (report) => send("POST", `/reports/${report.id}/take`),
});

offer({
  name: "finish",
  when: (report) => report.state === "open" && report.holder_id === me.id,
  label: () => "Finish",
  run: (report) => send("POST", `/reports/${report.id}/finish`),
});

offer({
  name: "private",
  when: (report) => report.person_id === me.id,
  label: (report) => (report.private ? "Make public" : "Make private"),
  run: (report) => send("POST", `/reports/${report.id}/private`, { private: !report.private }),
});
