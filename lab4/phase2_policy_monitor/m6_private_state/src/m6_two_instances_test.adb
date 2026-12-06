with Ada.Text_IO; use Ada.Text_IO;
with Policy_Decision;
with Policy_Monitor;
with Monitor_Instance;

use type Policy_Decision.Decision;

procedure M6_Two_Instances_Test with SPARK_Mode => Off is
   Baseline_State : Monitor_Instance.Instance_State;
   Tightened_State : Monitor_Instance.Instance_State;

   Allowed_Request : constant Policy_Decision.Request :=
     (Src      => Policy_Decision.HostA_10_9_0_5,
      Dst      => Policy_Decision.Host1_192_168_60_5,
      Proto    => Policy_Decision.ICMP,
      Dst_Port => 0,
      State    => Policy_Decision.New_Flow);

   procedure Check (Condition : Boolean; Label : String) is
   begin
      if not Condition then
         raise Program_Error with "Check failed: " & Label;
      end if;
      Put_Line ("PASS: " & Label);
   end Check;

   Baseline_Result  : Policy_Decision.Decision;
   Tightened_Result : Policy_Decision.Decision;
begin
   Monitor_Instance.Initialize
     (State => Baseline_State, Profile => Monitor_Instance.Baseline_Profile);
   Monitor_Instance.Initialize
     (State => Tightened_State,
      Profile => Monitor_Instance.Tightened_Block_Admin_Only);

   Check (Monitor_Instance.Is_Initialized (Baseline_State),
          "baseline initialized");
   Check (Monitor_Instance.Is_Initialized (Tightened_State),
          "tightened initialized");

   Monitor_Instance.Evaluate
     (State     => Baseline_State,
      Raw_Input => "block --ip 192.168.60.5",
      Role      => Policy_Monitor.Operator,
      Cmd       => Policy_Monitor.Block_Command,
      Opt       => Policy_Monitor.Block_IP_Option,
      Req       => Allowed_Request,
      Result    => Baseline_Result);

   Monitor_Instance.Evaluate
     (State     => Tightened_State,
      Raw_Input => "block --ip 192.168.60.5",
      Role      => Policy_Monitor.Operator,
      Cmd       => Policy_Monitor.Block_Command,
      Opt       => Policy_Monitor.Block_IP_Option,
      Req       => Allowed_Request,
      Result    => Tightened_Result);

   Check (Baseline_Result = Policy_Decision.Allow,
          "baseline allows operator block");
   Check (Tightened_Result = Policy_Decision.Deny,
          "tightened denies operator block");

   Check (Monitor_Instance.Requests_Processed (Baseline_State) = 1,
          "baseline request counter");
   Check (Monitor_Instance.Requests_Processed (Tightened_State) = 1,
          "tightened request counter");

   Check
     (Monitor_Instance.Last_Decision (Baseline_State) = Policy_Decision.Allow,
      "baseline last decision");
   Check
     (Monitor_Instance.Last_Decision (Tightened_State) = Policy_Decision.Deny,
      "tightened last decision");

   Put_Line ("M6 two-instance test passed.");
end M6_Two_Instances_Test;
