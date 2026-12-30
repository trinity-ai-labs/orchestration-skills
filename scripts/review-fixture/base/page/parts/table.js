import { el } from "./dom.js";

// Columns are { name, cell(row), number? }, and `kind` is the table's class.
export function table(kind, columns, rows, attributes = () => ({})) {
  const look = column => (column.number ? "number" : null);
  return el("table", { class: kind },
    el("thead", {}, el("tr", {}, columns.map(column =>
      el("th", { scope: "col", class: look(column) }, column.name)))),
    el("tbody", {}, rows.map(row =>
      el("tr", attributes(row), columns.map(column => el("td", { class: look(column) }, column.cell(row)))))));
}
