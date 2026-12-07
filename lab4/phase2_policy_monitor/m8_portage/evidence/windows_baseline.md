# Windows Baseline (M8)

- Build time (s): 0.87
- Test time (s): 0.03
- Flow proof time (s): 3.18
- Level-2 proof time (s): 12.20

## Commands used

- `gprbuild -P phase2_policy_monitor.gpr`
- `bin\policy_monitor_test.exe`
- `gnatprove -P phase2_policy_monitor.gpr --mode=flow --output-msg-only -cargs -IC:\Users\denis\.alire\lib\gcc\x86_64-w64-mingw32\16.1.0\adainclude`
- `gnatprove -P phase2_policy_monitor.gpr --mode=prove --level=2 --report=all -cargs -IC:\Users\denis\.alire\lib\gcc\x86_64-w64-mingw32\16.1.0\adainclude`

## Files

- windows_build.log
- windows_tests.log
- windows_gnatprove_flow.log
- windows_gnatprove_prove_level2.log
- windows_gnatprove_summary.txt
