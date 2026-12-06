# M8 Portage Comparison Table (Windows vs Linux)

| Item | Linux (GNAT) | Windows (GNAT) | Notes / Adaptations |
|---|---|---|---|
| Build command | `gprbuild -P phase2_policy_monitor.gpr` | `gprbuild -P phase2_policy_monitor.gpr` | |
| Build result | Filled by `collect_linux_baseline.sh` | Pending run on Windows | |
| Test command | `./bin/policy_monitor_test` | `bin\\policy_monitor_test.exe` | |
| Test result | Filled by `collect_linux_baseline.sh` | Pending run on Windows | |
| Flow proof command | `gnatprove --mode=flow` | same | |
| Flow proof result | Filled by `collect_linux_baseline.sh` | Pending run on Windows | |
| Level-2 proof command | `gnatprove --mode=prove --level=2` | same | |
| Level-2 proof result | Filled by `collect_linux_baseline.sh` | Pending run on Windows | |
| Build time (s) | Filled by `collect_linux_baseline.sh` | Pending | |
| Flow proof time (s) | Filled by `collect_linux_baseline.sh` | Pending | |
| Level-2 proof time (s) | Filled by `collect_linux_baseline.sh` | Pending | |
| Message differences | Fill after both runs | Fill after both runs | |

## Required statement

A virtual machine is not a distinct hardware platform. The M8 comparison is OS/toolchain-focused (Linux vs Windows GNAT) and not hardware-diversity evidence.
