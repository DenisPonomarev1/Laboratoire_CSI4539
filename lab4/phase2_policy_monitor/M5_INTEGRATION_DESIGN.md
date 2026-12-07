# M5 integrated secure processing path

M5 consolidates M1-M4 into one deterministic fail-closed processing pipeline.
Each request is checked in this order:

1. Per-client rate-limit gate (M4).
2. Input length/character validation gate (M1).
3. Command-to-enum consistency and whitelist gate (M2).
4. Role-based authorization gate (M2).
5. Policy decision gate (R7 lineage).
6. Audit append with explicit decision reason (M3).

The monitor must deny by default when any gate fails and still produce a
traceable audit entry for the decision path. The M5 checks verify this integrated
behavior with deterministic test markers and proof runs.
