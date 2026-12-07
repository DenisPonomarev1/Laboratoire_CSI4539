# M8 Portage Comparison Table (Windows vs Linux)

| Item | Linux (GNAT) | Windows (GNAT) | Notes / Adaptations |
|---|---|---|---|
| Build command | `gprbuild -P phase2_policy_monitor.gpr` | `gprbuild -P phase2_policy_monitor.gpr` | |
| Build result | PASS (see `evidence/linux_build.log`) | PENDING (Windows host required) | Same source tree; no source changes between OS runs. |
| Test command | `./bin/policy_monitor_test` | `bin\\policy_monitor_test.exe` | |
| Test result | PASS (see `evidence/linux_tests.log`) | PENDING (Windows host required) | Expected same functional outputs; path separator differs. |
| Flow proof command | `gnatprove --mode=flow` | same | |
| Flow proof result | PASS (see `evidence/linux_gnatprove_flow.log`) | PENDING (Windows host required) | Compare warning/error classes and summary counts. |
| Level-2 proof command | `gnatprove --mode=prove --level=2` | same | |
| Level-2 proof result | PASS (see `evidence/linux_gnatprove_prove_level2.log`) | PENDING (Windows host required) | Compare unproved/warning presence and prover profile. |
| Build time (s) | See `evidence/linux_baseline.md` | PENDING | Regenerated at each Linux baseline run. |
| Test time (s) | See `evidence/linux_baseline.md` | PENDING | Regenerated at each Linux baseline run. |
| Flow proof time (s) | See `evidence/linux_baseline.md` | PENDING | Regenerated at each Linux baseline run. |
| Level-2 proof time (s) | See `evidence/linux_baseline.md` | PENDING | Regenerated at each Linux baseline run. |
| Message differences | No Linux-side warnings blocking completion | PENDING | Final M8 closes after a Windows GNAT run captures equivalent logs. |

## Environment constraint

This repository run was performed on an Ubuntu VM only. A Linux VM cannot
produce Windows GNAT runtime/proof artifacts by itself. The Windows column must
be completed on a Windows machine with GNAT installed, then committed.

## Required statement

A virtual machine is not a distinct hardware platform. The M8 comparison is OS/toolchain-focused (Linux vs Windows GNAT) and not hardware-diversity evidence.
