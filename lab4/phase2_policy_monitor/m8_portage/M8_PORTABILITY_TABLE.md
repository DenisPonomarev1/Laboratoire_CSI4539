# M8 Portage Comparison Table (Windows vs Linux)

| Item | Linux (GNAT) | Windows (GNAT) | Notes / Adaptations |
|---|---|---|---|
| Build command | `gprbuild -P phase2_policy_monitor.gpr` | `gprbuild -P phase2_policy_monitor.gpr` | Same command on both systems. |
| Build result | `policy_monitor_test` up to date | `policy_monitor_test.exe` up to date | Both builds successful. |
| Test command | `./bin/policy_monitor_test` | `bin\\policy_monitor_test.exe` | |
| Test result | `M1/M2 monitor tests passed.` | `M1-M4 monitor tests passed.` | Linux baseline evidence in repo is an older subset; rerun Linux on the same commit for strict apples-to-apples. |
| Flow proof command | `gnatprove --mode=flow` | `gnatprove --mode=flow -cargs -IC:\\Users\\denis\\.alire\\lib\\gcc\\x86_64-w64-mingw32\\16.1.0\\adainclude` | Windows GNATprove required explicit runtime include path (`system.ads` lookup fix). |
| Flow proof result | Summary generated (`obj/gnatprove/gnatprove.out`) | `Success: all checks proved (55 checks).` | Both runs succeeded. |
| Level-2 proof command | `gnatprove --mode=prove --level=2` | `gnatprove --mode=prove --level=2 --report=all -cargs -IC:\\Users\\denis\\.alire\\lib\\gcc\\x86_64-w64-mingw32\\16.1.0\\adainclude` | Same adaptation as flow mode. |
| Level-2 proof result | Summary generated (`obj/gnatprove/gnatprove.out`) | `Success: all checks proved (93 checks).` | Windows run proved all checks. |
| Build time (s) | `0.47` | `0.87` | From `linux_baseline.md` and `windows_baseline.md`. |
| Flow proof time (s) | `0.94` | `3.18` | |
| Level-2 proof time (s) | `4.44` | `12.20` | |
| Message differences | Linux logs are shorter (`Phase 1 of 2`). | Windows logs show `Phase 1 of 3` and an informational note on contextual analysis of `Is_IPv4_Address`. | Difference is informational; proofs still discharge on Windows. |

## Required statement

A virtual machine is not a distinct hardware platform. The M8 comparison is OS/toolchain-focused (Linux vs Windows GNAT) and not hardware-diversity evidence.
