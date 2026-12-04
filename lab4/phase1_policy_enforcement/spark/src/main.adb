with Ada.Text_IO;
with Policy_Decision;

procedure Main is
   use Ada.Text_IO;
   use Policy_Decision;

   Allowed_New : constant Request :=
     (Src      => HostA_10_9_0_5,
      Dst      => Host1_192_168_60_5,
         Proto    => ICMP,
         Dst_Port => 0,
      State    => New_Flow);

   Blocked_New : constant Request :=
     (Src      => HostA_10_9_0_5,
      Dst      => Host2_192_168_60_6,
         Proto    => ICMP,
         Dst_Port => 0,
      State    => New_Flow);
begin
   Put_Line ("Allowed case decision: " & Decision'Image (Decide (Allowed_New)));
   Put_Line ("Blocked case decision: " & Decision'Image (Decide (Blocked_New)));
end Main;
