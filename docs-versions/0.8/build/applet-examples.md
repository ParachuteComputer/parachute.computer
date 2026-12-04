# Three applets to copy from

> Whole applets the Parachute app runs as written: a list you add to and tick, a dashboard with a drawer, a form that logs records.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/applet-examples.md

*On a 0.8 server:* write the same records with `create-note`: `content` for `body`, `metadata` for `fields`.

Three whole applets, each a record the Parachute app runs as written. Copy the nearest one and change it: the
folder, the fields (use the vault's own: `list-types`), the words. Every part they use, and the rest: [Components](https://parachute.computer/docs/v/0.8/build/components.md).

## 1. A list you add to and tick

It shows the plain shape: read, a line to add, a row that ticks. `Page`, `Field`, `List`, `Empty`, `Loading`, `Problem`, `toast`, `when`. No CSS.

```json
create-record {
  "path": "Applets/Tasks",
  "extension": "tsx",
  "tags": [
    "applet"
  ],
  "fields": {
    "applet": {
      "contract": 2,
      "id": "tasks",
      "name": "Tasks",
      "glyph": "✓",
      "note": "what's open, a line to add one, a tap to tick one done",
      "access": [
        {
          "vault": "here",
          "allow": [
            {
              "path": "Tasks/",
              "verbs": [
                "read",
                "create",
                "update"
              ]
            }
          ]
        }
      ]
    },
    "opens": [
      {
        "type": "task",
        "path": "Tasks/"
      }
    ]
  },
  "body": "<the code below, as one string>"
}
```

```tsx
import { useEffect, useState } from "react";
import { Empty, Field, List, Loading, Page, Problem, ready, toast, vault, when } from "parachute";

type Task = { id: string; path: string; updatedAt: string | null; fields?: { status?: string; due?: string } };

export default function Tasks() {
  const [tasks, setTasks] = useState<Task[] | null>(null);
  const [error, setError] = useState<unknown>(null);
  const load = () =>
    vault.queryRecords({ pathPrefix: "Tasks/", includeFields: true }).then((found: Task[]) => { setTasks(found); setError(null); }, setError);
  useEffect(() => { ready().then(load); }, []);
  const add = async (title: string) => {
    if (!title.trim()) return;
    try {
      await vault.createRecord({ path: `Tasks/${title.trim()}`, body: "", fields: { status: "open" } });
    } catch {
      toast("Not added: is there one by that name?", { error: true });
    }
    await load();
  };
  const tick = async (task: Task) => {
    try {
      await vault.updateRecord(task.id, { if_updated_at: task.updatedAt, fields: { status: "done" } });
      toast("Done");
    } catch {
      toast("Not saved: it changed somewhere else", { error: true });
    }
    await load();
  };
  const open = (tasks ?? []).filter((t) => t.fields?.status !== "done");
  return (
    <Page title="Tasks" onRefresh={load}>
      <Field label="Add a task" placeholder="What needs doing?" action="Add" onAction={add} />
      {error ? <Problem error={error} onRetry={load}>Couldn't read your tasks.</Problem>
        : tasks === null ? <Loading />
        : open.length === 0 ? <Empty>Nothing open.</Empty>
        : <List label="Open" rows={open.map((t) => ({
            key: t.id, title: t.path.replace("Tasks/", ""), aside: t.fields?.due ? when.short(t.fields.due) : undefined,
            check: false, onPress: () => tick(t),
          }))} />}
    </Page>
  );
}
```

## 2. A dashboard with a drawer

It shows figures (`Figure`) on a `pa-grid`, a `List` per stage, a status as a word (`under: "Overdue"`), today as a date, and a `Drawer` with `Fields` that changes the record. No CSS.

```json
create-record {
  "path": "Applets/Projects",
  "extension": "tsx",
  "tags": [
    "applet"
  ],
  "fields": {
    "applet": {
      "contract": 2,
      "id": "projects",
      "name": "Projects",
      "glyph": "▦",
      "note": "three figures, then every project by stage; tap one to change it",
      "access": [
        {
          "vault": "here",
          "allow": [
            {
              "path": "Projects/",
              "verbs": [
                "read",
                "update"
              ]
            }
          ]
        }
      ]
    },
    "needs": 12
  },
  "body": "<the code below, as one string>"
}
```

```tsx
import { useEffect, useState } from "react";
import { Drawer, Empty, Fields, Figure, List, Loading, Page, Problem, ready, toast, vault, when } from "parachute";

type Project = { id: string; path: string; updatedAt: string | null; fields?: { stage?: string; due?: string; budget?: number; client?: string } };
const STAGES = ["idea", "doing", "done"];
const LABEL: Record<string, string> = { idea: "Ideas", doing: "In progress", done: "Done" };
const name = (p: Project) => p.path.replace("Projects/", "");

export default function Projects() {
  const [projects, setProjects] = useState<Project[] | null>(null);
  const [error, setError] = useState<unknown>(null);
  const [openId, setOpenId] = useState<string | null>(null);
  const load = () =>
    vault.queryRecords({ pathPrefix: "Projects/", includeFields: true }).then((found: Project[]) => { setProjects(found); setError(null); }, setError);
  useEffect(() => { ready().then(load); }, []);
  if (error) return <Page title="Projects"><Problem error={error} onRetry={load}>Couldn't read your projects.</Problem></Page>;
  if (projects === null) return <Page title="Projects"><Loading /></Page>;

  // today as a field holds a date ("2026-12-01"): dates of that shape compare as text
  const today = when.stamp(Date.now()).slice(0, 10);
  const late = (p: Project) => p.fields?.stage !== "done" && !!p.fields?.due && p.fields.due < today;
  const doing = projects.filter((p) => p.fields?.stage === "doing");
  const budget = doing.reduce((sum, p) => sum + (p.fields?.budget ?? 0), 0);
  const open = projects.find((p) => p.id === openId) ?? null;
  const save = async (field: string, value: unknown) => {
    if (!open) return;
    try {
      // the saved record comes back: keep it, so the next change carries its new updatedAt
      const saved: Project = await vault.updateRecord(open.id, { if_updated_at: open.updatedAt, fields: { [field]: value } });
      setProjects((all) => (all ?? []).map((p) => (p.id === saved.id ? { ...p, ...saved, fields: { ...p.fields, [field]: value } } : p)));
      toast("Saved");
    } catch (e) {
      const elsewhere = (e as { status?: number }).status === 409;
      toast(elsewhere ? "Not saved: it changed somewhere else" : "Not saved: try again", { error: true });
      if (elsewhere) await load();
      throw e; // Fields puts the old value back
    }
  };
  return (
    <Page title="Projects" onRefresh={load} wide>
      <div className="pa-grid">
        <Figure label="In progress" value={doing.length} />
        <Figure label="Overdue" value={projects.filter(late).length} />
        <Figure label="Budget in progress" value={budget.toLocaleString()} />
      </div>
      {projects.length === 0 ? <Empty>No projects yet. Ask your AI to add one.</Empty>
        : <div className="pa-grid">
            {STAGES.map((stage) => {
              const rows = projects.filter((p) => (p.fields?.stage ?? "idea") === stage);
              return <List key={stage} label={`${LABEL[stage]} · ${rows.length}`} rows={rows.map((p) => ({
                key: p.id, title: name(p), meta: p.fields?.client || undefined,
                aside: p.fields?.due ? when.short(p.fields.due) : undefined,
                under: late(p) ? "Overdue" : undefined, onPress: () => setOpenId(p.id),
              }))} />;
            })}
          </div>}
      <Drawer open={!!open} onClose={() => setOpenId(null)} title={open ? name(open) : undefined}>
        {open && <Fields label="This project" onSave={save} fields={[
          { name: "stage", kind: "choice", choices: STAGES, value: open.fields?.stage ?? "idea" },
          { name: "due", kind: "date", value: open.fields?.due ?? "" },
          { name: "budget", kind: "number", value: open.fields?.budget ?? 0 },
        ]} />}
      </Drawer>
    </Page>
  );
}
```

## 3. A form that logs a record

It shows `Fields` as a form (a date, a number, a choice) held as state until the `Button` saves it as a new record; a total in the page's `kicker`; records ordered by a field. No CSS.

```json
create-record {
  "path": "Applets/Runs",
  "extension": "tsx",
  "tags": [
    "applet"
  ],
  "fields": {
    "applet": {
      "contract": 2,
      "id": "runs",
      "name": "Runs",
      "glyph": "↗",
      "note": "log a run; the last ten and this month's distance",
      "access": [
        {
          "vault": "here",
          "allow": [
            {
              "path": "Runs/",
              "verbs": [
                "read",
                "create"
              ]
            }
          ]
        }
      ]
    },
    "opens": [
      {
        "type": "run",
        "path": "Runs/"
      }
    ],
    "needs": 3
  },
  "body": "<the code below, as one string>"
}
```

```tsx
import { useEffect, useState } from "react";
import { Button, Empty, Fields, List, Loading, Page, Problem, ready, toast, vault, when } from "parachute";

type Run = { id: string; path: string; fields?: { date?: string; km?: number; felt?: string } };
const today = () => when.stamp(Date.now()).slice(0, 10);

export default function Runs() {
  const [runs, setRuns] = useState<Run[] | null>(null);
  const [error, setError] = useState<unknown>(null);
  // the run being written: a form is state until it is saved as a record
  const [draft, setDraft] = useState<{ date: string; km: number | null; felt: string }>({ date: today(), km: null, felt: "ok" });
  const [busy, setBusy] = useState(false);
  const load = () =>
    vault.queryRecords({ pathPrefix: "Runs/", includeFields: true, orderBy: "date", sort: "desc", limit: 50 })
      .then((found: Run[]) => { setRuns(found); setError(null); }, setError);
  useEffect(() => { ready().then(load); }, []);
  const add = async () => {
    if (!draft.date) { toast("Pick a date first", { error: true }); return; }
    if (!draft.km || draft.km <= 0) { toast("Add a distance first", { error: true }); return; }
    setBusy(true);
    try {
      // a name of its own for each: the run's day, then this moment to the second
      await vault.createRecord({ path: `Runs/${draft.date} at ${when.path(Date.now(), true).slice(11)}`, body: "", fields: { date: draft.date, km: draft.km, felt: draft.felt } });
      toast("Logged");
      setDraft({ date: today(), km: null, felt: "ok" });
    } catch {
      toast("Not logged: try again", { error: true });
    }
    setBusy(false);
    await load();
  };
  const month = today().slice(0, 7);
  const total = (runs ?? []).filter((r) => r.fields?.date?.startsWith(month)).reduce((sum, r) => sum + (r.fields?.km ?? 0), 0);
  return (
    <Page title="Runs" kicker={runs ? `${total.toFixed(1)} km this month` : undefined} onRefresh={load}>
      <Fields label="A new run" onSave={(field, value) => setDraft((d) => ({ ...d, [field]: value }))} fields={[
        { name: "date", label: "Date", kind: "date", value: draft.date },
        { name: "km", label: "Distance (km)", kind: "number", value: draft.km },
        { name: "felt", label: "How it felt", kind: "choice", choices: ["easy", "ok", "hard"], value: draft.felt },
      ]} />
      <div className="pa-actions"><Button kind="primary" busy={busy} onClick={add}>Log this run</Button></div>
      {error ? <Problem error={error} onRetry={load}>Couldn't read your runs.</Problem>
        : runs === null ? <Loading />
        : runs.length === 0 ? <Empty>No runs yet. Log one above.</Empty>
        : <List label="Last ten" rows={runs.slice(0, 10).map((r) => ({
            key: r.id, title: `${(r.fields?.km ?? 0).toFixed(1)} km`, meta: r.fields?.felt,
            aside: r.fields?.date ? when.short(r.fields.date) : undefined,
          }))} />}
    </Page>
  );
}
```

Longer ones from the app's own guide (recipe cards, a home applet, an area with its room): [worked examples](https://parachute.computer/docs/v/0.8/build/reference/applet-examples.md).

---

For people: https://parachute.computer/docs/build/applet-examples/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: copied by scripts/docs-sync.mjs from parachute-core packages/vault/core/src/build-recipes.ts at 18f180d (appletExamples; pull request 201, in 0.9.0), the text its pages-and-applets skill and its docs tool hand an AI from that release on; each example passes the app's manifest check, its transpile and its design rules with no finding (npm run docs:check-applet)

