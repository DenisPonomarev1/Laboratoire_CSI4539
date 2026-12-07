# M4 per-client rate limit

For this lab, a client is identified by its source IPv4 address. The monitor
uses a fixed table for up to 256 active client windows; no dynamic allocation
is used.

Each client's first request starts a one-second fixed window. The first ten
requests in that window proceed to input validation and policy checks. Further
requests in the same window are denied and recorded with the
`Denied_Rate_Limit` audit reason. A request at least 1,000 milliseconds after
the window start begins a new window.

If the supplied clock moves backwards for a known client, that request is
denied and audited rather than resetting the quota. If all 256 table slots
belong to clients whose windows have not expired, a new client's request is
denied and audited with `Denied_Client_Table_Full`. Expired slots can be
reused. The test harness supplies deterministic timestamps; a real caller must
supply the source IP and a monotonic millisecond clock.

The fixed-window policy is deliberately simple: the limit applies within each
one-second window, not to every possible rolling one-second interval.
