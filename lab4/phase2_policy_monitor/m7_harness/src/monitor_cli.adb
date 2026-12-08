with Ada.Command_Line;
with Ada.Exceptions;
with Ada.Text_IO;
with Audit_Log;
with Policy_Decision;
with Policy_Monitor;
with Rate_Limiter;

use type Policy_Decision.Decision;
use type Audit_Log.Append_Result;
use type Audit_Log.Decision_Kind;

procedure Monitor_Cli with SPARK_Mode => Off is
   Buffer : String (1 .. 2048);
   Last   : Natural := 0;

   Allowed_Request : constant Policy_Decision.Request :=
     (Src      => Policy_Decision.HostA_10_9_0_5,
      Dst      => Policy_Decision.Host1_192_168_60_5,
      Proto    => Policy_Decision.ICMP,
      Dst_Port => 0,
      State    => Policy_Decision.New_Flow);

begin
   begin
      Ada.Text_IO.Get_Line (Buffer, Last);
   exception
      when Ada.Text_IO.End_Error =>
         Last := 0;
   end;

   declare
      Input : constant String := (if Last > 0 then Buffer (1 .. Last) else "");
      Limiter       : Rate_Limiter.State;
      Log           : Audit_Log.Queue;
      Result        : Policy_Decision.Decision;
      Rate_Result   : Rate_Limiter.Check_Result;
      Log_Result    : Audit_Log.Append_Result;
      Audit_Item    : Audit_Log.Audit_Entry;
      Found         : Boolean;
      Audit_Logged  : Boolean;
   begin
      Rate_Limiter.Initialize (Limiter);
      Audit_Log.Initialize (Log);

      Policy_Monitor.Process_Request
        (Raw_Input    => Input,
         Role         => Policy_Monitor.Admin,
         Cmd          => Policy_Monitor.Status_Command,
         Opt          => Policy_Monitor.No_Option,
         Req          => Allowed_Request,
         Client       => (10, 9, 0, 5),
         Timestamp_Ms => 123,
         Limiter      => Limiter,
         Log          => Log,
         Result       => Result,
         Rate_Result  => Rate_Result,
         Log_Result   => Log_Result);

      Ada.Text_IO.Put_Line ("DECISION=" & Policy_Decision.Decision'Image (Result));

      Audit_Logged :=
        Audit_Log.Size (Log) = 1 and then Log_Result = Audit_Log.Stored;
      if Audit_Logged then
         Audit_Log.Read_At (Log, 1, Audit_Item, Found);
         Audit_Logged :=
           Found
           and then
             Audit_Item.Decision =
               (if Result = Policy_Decision.Allow
                then Audit_Log.Allowed
                else Audit_Log.Denied);
      end if;

      if Audit_Logged then
         Ada.Text_IO.Put_Line ("AUDIT_LOGGED=YES");
         Ada.Text_IO.Put_Line
           ("AUDIT_DECISION=" &
            Audit_Log.Decision_Kind'Image (Audit_Item.Decision));
         Ada.Text_IO.Put_Line
           ("AUDIT_REASON=" &
            Audit_Log.Decision_Reason'Image (Audit_Item.Reason));
      else
         Ada.Text_IO.Put_Line ("AUDIT_LOGGED=NO");
      end if;

      if Result = Policy_Decision.Deny or else not Audit_Logged then
         Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
      else
         Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Success);
      end if;
   end;
exception
   when E : others =>
      Ada.Text_IO.Put_Line ("DECISION=ERROR");
      Ada.Text_IO.Put_Line ("ERROR_CLASS=" & Ada.Exceptions.Exception_Name (E));
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
end Monitor_Cli;
