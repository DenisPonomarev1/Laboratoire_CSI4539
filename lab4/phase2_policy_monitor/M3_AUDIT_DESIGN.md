# M3 audit queue

The monitor stores the most recent 256 decisions in a fixed-size circular
buffer. Each entry contains the caller-supplied timestamp in milliseconds,
the allow/deny result, and the reason for the decision.

Entries are read from oldest to newest. When the queue is full, an append
replaces the oldest entry, advances the head, and returns
`Overflow_Signaled`. The queue also retains an overflow flag that callers can
query. Thus the log keeps the newest decisions while explicitly signalling
that older audit data was overwritten.

The buffer is statically allocated, so appending entries does not require
dynamic allocation. The caller supplies the timestamp; the current test uses
deterministic timestamps to verify ordering and wraparound.
