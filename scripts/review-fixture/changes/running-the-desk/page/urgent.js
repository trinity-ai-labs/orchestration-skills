import { me, offer } from "./board.js";
import { send } from "./send.js";

offer({
  name: "urgent",
  when: (report) => me.desk && report.state === "open",
  label: (report) => (report.urgent ? "Not urgent" : "Mark urgent"),
  run: (report) => send("POST", `/reports/${report.id}/urgent`, { urgent: !report.urgent }),
});
