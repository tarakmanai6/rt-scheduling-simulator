# Real-Time Scheduling Simulator

A browser-based simulator that answers one question: **given a set of tasks with priorities, execution times, periods and deadlines, which task runs at each moment, and do the deadlines hold?**

It compares classic CPU scheduling algorithms on the same workload, draws the resulting CPU timeline, and checks the outcome against standard real-time schedulability tests.

## Features

- **Task editor**: release time, execution time, priority, period (blank for a one-shot job) and relative deadline for each task.
- **Five algorithms**
  | Algorithm | Core idea | Preemptive |
  |---|---|---|
  | FCFS | Jobs run to completion in arrival order | No |
  | Round Robin | Ready jobs take turns in fixed time slices (configurable quantum) | At quantum expiry |
  | Fixed priority | Lowest priority number runs | Yes |
  | RMS (Rate Monotonic) | Shorter period means higher fixed priority | Yes |
  | EDF (Earliest Deadline First) | Closest absolute deadline runs | Yes |
- **Event-driven engine**: simulates arrivals, preemption, completion, deadline checks and idle intervals. It jumps from event to event instead of stepping through every time unit.
- **Timeline (Gantt chart)**: a CPU row plus one row per task, with release and deadline markers, missed deadlines in red and hatching on execution that runs past a deadline.
- **Time inspector**: drag the slider or click the chart to see the running job, the ready queue and the events at any instant.
- **Schedulability analysis**: total utilization U, the Liu & Layland bound for RMS, exact response-time analysis for RMS, and the utilization or density test for EDF.
- **Comparison view**: deadline misses, average and maximum response time, waiting time, context switches and preemptions for every algorithm on the same workload, with aligned timelines.
- **Reproducible scenarios**: five built-in presets, plus export and import of any scenario as JSON.
- **Built-in tests**: 12 deterministic checks that run in the page against the same engine, covering simultaneous releases, preemption, idle CPU, ties, overload and the drop-on-miss policy.

## Run it

### With Docker

```bash
docker compose up -d --build
```

Then open http://localhost:8080. Stop it with:

```bash
docker compose down
```

The image builds in two stages. Alpine wraps `rt-scheduler.html` into a complete HTML document, then `nginx:1.27-alpine` serves it.

### Without Docker

Open `rt-scheduler.html` directly in a browser. It has no build step and no dependencies.

## Scheduling rules and conventions

These are the rules the engine follows. The built-in tests check them.

- Time is in abstract units, and context switches cost nothing.
- Simultaneous arrivals are ordered by priority (1 is highest), then by their order in the task list.
- **Round Robin**: a job that uses up its quantum goes to the back of the queue, behind any job that arrives at that same instant.
- **EDF / RMS / Fixed priority**: when two jobs tie on the scheduling key, the running job keeps the CPU, so a tie never causes a preemption.
- A job that finishes exactly at its deadline is on time.
- On a deadline miss, the late job either keeps running or is dropped. You choose this in the simulation settings.
- The schedulability tests assume periodic tasks released together at t = 0. Release offsets and one-shot jobs only appear in the timeline.

## Project structure

```
rt-scheduler.html    The whole app: markup, styles, scheduling engine, UI and tests
Dockerfile           Two-stage build: wrap the page, serve it with nginx
nginx.conf           Web server configuration
docker-compose.yml   Runs the container on port 8080
```

The scheduling engine (`simulate()` in `rt-scheduler.html`) is a pure function with no dependency on the interface. It takes a task list and a configuration and returns the segments, events, per-job results and metrics. That separation makes it straightforward to port to TypeScript, C++ or Rust.

## Limitations

Simulation results do not imply timing guarantees on physical embedded hardware. The model ignores context-switch overhead, interrupts, caches, shared resources and blocking.

The page loads its fonts from Google Fonts. Without internet access it falls back to system fonts, and everything else still works.
