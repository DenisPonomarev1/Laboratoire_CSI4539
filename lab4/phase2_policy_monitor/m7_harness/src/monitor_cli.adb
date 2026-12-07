with Ada.Command_Line;
with Ada.Text_IO;
with Policy_Decision;
with Policy_Monitor;

use type Policy_Decision.Decision;

procedure Monitor_Cli with SPARK_Mode => Off is
   Buffer : String (1 .. 2048);
   Last   : Natural := 0;

   Allowed_Request : constant Policy_Decision.Request :=
     (Src      => Policy_Decision.HostA_10_9_0_5,
      Dst      => Policy_Decision.Host1_192_168_60_5,
      Proto    => Policy_Decision.ICMP,
      Dst_Port => 0,
      State    => Policy_Decision.New_Flow);

   Input : String := "";
   Result : Policy_Decision.Decision;
begin
   begin
      Ada.Text_IO.Get_Line (Buffer, Last);
      if Last > 0 then
         Input := Buffer (1 .. Last);
      else
         Input := "";
      end if;
   exception
      when Ada.Text_IO.End_Error =>
         Input := "";
   end;

   Result := Policy_Monitor.Process_Request
     (Raw_Input => Input,
      Role      => Policy_Monitor.Admin,
      Cmd       => Policy_Monitor.Status_Command,
      Opt       => Policy_Monitor.No_Option,
      Req       => Allowed_Request);

   Ada.Text_IO.Put_Line ("DECISION=" & Policy_Decision.Decision'Image (Result));

   if Result = Policy_Decision.Deny then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   else
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
   end if;
end Monitor_Cli;
