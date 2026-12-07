with Audit_Log;
with Policy_Decision;
with Policy_Monitor;
with Rate_Limiter;

use type Policy_Monitor.Command;
use type Policy_Monitor.User_Role;

package body Monitor_Instance with SPARK_Mode => On is
   function Is_Initialized (State : Instance_State) return Boolean is
     (State.Initialized);

   function Current_Profile (State : Instance_State) return Policy_Profile is
     (State.Profile);

   function Requests_Processed (State : Instance_State) return Natural is
     (State.Processed);

   function Last_Decision
     (State : Instance_State) return Policy_Decision.Decision is
     (State.Last);

   procedure Initialize
     (State   : out Instance_State;
      Profile : in Policy_Profile := Baseline_Profile)
   is
   begin
      State :=
        (Initialized => True,
         Profile     => Profile,
         Processed   => 0,
         Last        => Policy_Decision.Deny);
   end Initialize;

   procedure Set_Profile
     (State   : in out Instance_State;
      Profile : in Policy_Profile)
   is
   begin
      State.Profile := Profile;
   end Set_Profile;

   procedure Evaluate
     (State     : in out Instance_State;
      Raw_Input : String;
      Role      : Policy_Monitor.User_Role;
      Cmd       : Policy_Monitor.Command;
      Opt       : Policy_Monitor.Command_Option;
      Req       : Policy_Decision.Request;
      Result    : out Policy_Decision.Decision)
   is
   begin
      if not State.Initialized then
         Result := Policy_Decision.Deny;
         State.Last := Result;
         return;
      end if;

      if State.Profile = Tightened_Block_Admin_Only
        and then Cmd = Policy_Monitor.Block_Command
        and then Role /= Policy_Monitor.Admin
      then
         Result := Policy_Decision.Deny;
      else
         declare
            Limiter : Rate_Limiter.State;
            Log : Audit_Log.Queue;
            Rate_Result : Rate_Limiter.Check_Result;
            Log_Result : Audit_Log.Append_Result;
         begin
            Rate_Limiter.Initialize (Limiter);
            Audit_Log.Initialize (Log);

            Policy_Monitor.Process_Request
              (Raw_Input    => Raw_Input,
               Role         => Role,
               Cmd          => Cmd,
               Opt          => Opt,
               Req          => Req,
               Client       => (10, 9, 0, 5),
               Timestamp_Ms => 123,
               Limiter      => Limiter,
               Log          => Log,
               Result       => Result,
               Rate_Result  => Rate_Result,
               Log_Result   => Log_Result);
         end;
      end if;

      if State.Processed < Natural'Last then
         State.Processed := State.Processed + 1;
      end if;

      State.Last := Result;
   end Evaluate;
end Monitor_Instance;
