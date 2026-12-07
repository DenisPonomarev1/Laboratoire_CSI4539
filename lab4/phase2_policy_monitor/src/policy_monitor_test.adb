with Ada.Text_IO; use Ada.Text_IO;
with Audit_Log;
with Rate_Limiter;
with Validator;
with Policy_Decision;
with Policy_Monitor;

use type Policy_Decision.Decision;
use type Audit_Log.Decision_Kind;
use type Audit_Log.Decision_Reason;
use type Audit_Log.Append_Result;
use type Rate_Limiter.Check_Result;

procedure Policy_Monitor_Test with SPARK_Mode => Off is
   Valid_256 : constant String (1 .. 256) := (others => 'A');
   Too_Long  : constant String (1 .. 257) := (others => 'A');
   Bad_Char  : constant String := "PING; something";
   Allowed_Request : constant Policy_Decision.Request :=
     (Src      => Policy_Decision.HostA_10_9_0_5,
      Dst      => Policy_Decision.Host1_192_168_60_5,
      Proto    => Policy_Decision.ICMP,
      Dst_Port => 0,
      State    => Policy_Decision.New_Flow);
   R7_Denied_Request : constant Policy_Decision.Request :=
     (Src      => Policy_Decision.HostA_10_9_0_5,
      Dst      => Policy_Decision.Host1_192_168_60_5,
      Proto    => Policy_Decision.TCP,
      Dst_Port => 80,
      State    => Policy_Decision.New_Flow);

   procedure Check
     (Label    : String;
      Input    : String;
      Expected : Boolean)
   is
      Accepted      : Boolean;
      Copied_Length : Validator.Valid_Length;
      Output        : Validator.Buffer_String;
   begin
      Validator.Validate_And_Copy
        (Input         => Input,
         Accepted      => Accepted,
         Copied_Length => Copied_Length,
         Output        => Output);

      pragma Assert (Accepted = Expected);
      if Expected then
         pragma Assert (Copied_Length = Input'Length);
         pragma Assert (Output (1 .. Input'Length) = Input);
      else
         pragma Assert (Copied_Length = 0);
      end if;

      Put_Line (Label & ": " & (if Accepted then "ACCEPT" else "REJECT"));
   end Check;

   procedure Check_Monitor
     (Label    : String;
      Input    : String;
      Role     : Policy_Monitor.User_Role;
      Cmd      : Policy_Monitor.Command;
      Opt      : Policy_Monitor.Command_Option;
      Expected : Policy_Decision.Decision;
      Req      : Policy_Decision.Request := Allowed_Request;
      Client   : Rate_Limiter.Client_IP := (10, 9, 0, 5))
   is
      Log        : Audit_Log.Queue;
      Limiter    : Rate_Limiter.State;
      Result     : Policy_Decision.Decision;
      Rate_Result : Rate_Limiter.Check_Result;
      Log_Result : Audit_Log.Append_Result;
      Audit_Record : Audit_Log.Audit_Entry;
      Found      : Boolean;
   begin
      Audit_Log.Initialize (Log);
      Rate_Limiter.Initialize (Limiter);
      Policy_Monitor.Process_Request
        (Raw_Input    => Input,
         Role         => Role,
         Cmd          => Cmd,
         Opt          => Opt,
         Req          => Req,
         Client       => Client,
         Timestamp_Ms => 123,
         Limiter      => Limiter,
         Log          => Log,
         Result       => Result,
         Rate_Result  => Rate_Result,
         Log_Result   => Log_Result);

      pragma Assert (Result = Expected);
      pragma Assert (Rate_Result = Rate_Limiter.Within_Limit);
      pragma Assert (Log_Result = Audit_Log.Stored);
      pragma Assert (Audit_Log.Size (Log) = 1);
      Audit_Log.Read_At (Log, 1, Audit_Record, Found);
      pragma Assert (Found);
      pragma Assert (Audit_Record.Timestamp_Ms = 123);
      pragma Assert
        (Audit_Record.Decision =
           (if Expected = Policy_Decision.Allow
            then Audit_Log.Allowed
            else Audit_Log.Denied));
      Put_Line (Label & ": " & Policy_Decision.Decision'Image (Result));
   end Check_Monitor;

   procedure Check_Audit_Saturation is
      Log        : Audit_Log.Queue;
      Limiter    : Rate_Limiter.State;
      Result     : Policy_Decision.Decision;
      Rate_Result : Rate_Limiter.Check_Result;
      Log_Result : Audit_Log.Append_Result;
      Audit_Record : Audit_Log.Audit_Entry;
      Found      : Boolean;
   begin
      Audit_Log.Initialize (Log);
      Rate_Limiter.Initialize (Limiter);
      for I in 1 .. Audit_Log.Capacity + 1 loop
         Policy_Monitor.Process_Request
           (Raw_Input    => "status",
            Role         => Policy_Monitor.Admin,
            Cmd          => Policy_Monitor.Status_Command,
            Opt          => Policy_Monitor.No_Option,
            Req          => Allowed_Request,
            Client       => (10, 9, 0, 5),
            Timestamp_Ms => I * Rate_Limiter.Window_Length_Ms,
            Limiter      => Limiter,
            Log          => Log,
            Result       => Result,
            Rate_Result  => Rate_Result,
            Log_Result   => Log_Result);

         pragma Assert (Result = Policy_Decision.Allow);
         pragma Assert (Rate_Result = Rate_Limiter.Within_Limit);
         if I <= Audit_Log.Capacity then
            pragma Assert (Log_Result = Audit_Log.Stored);
         else
            pragma Assert (Log_Result = Audit_Log.Overflow_Signaled);
         end if;
      end loop;

      pragma Assert (Audit_Log.Size (Log) = Audit_Log.Capacity);
      pragma Assert (Audit_Log.Overflowed (Log));
      Audit_Log.Read_At (Log, 1, Audit_Record, Found);
      pragma Assert
        (Found and then
           Audit_Record.Timestamp_Ms = 2 * Rate_Limiter.Window_Length_Ms);
      Audit_Log.Read_At
        (Log, Audit_Log.Capacity, Audit_Record, Found);
      pragma Assert
        (Found and then
           Audit_Record.Timestamp_Ms =
             (Audit_Log.Capacity + 1) * Rate_Limiter.Window_Length_Ms);
      Put_Line
        ("Audit queue: 256 entries retained; 257th append signaled overflow.");
   end Check_Audit_Saturation;

   procedure Check_Rate_Limit is
      Log          : Audit_Log.Queue;
      Limiter      : Rate_Limiter.State;
      Result       : Policy_Decision.Decision;
      Rate_Result  : Rate_Limiter.Check_Result;
      Log_Result   : Audit_Log.Append_Result;
      Rate_Record  : Audit_Log.Audit_Entry;
      Found        : Boolean;
      Client_A     : constant Rate_Limiter.Client_IP := (10, 9, 0, 5);
      Client_B     : constant Rate_Limiter.Client_IP := (10, 9, 0, 6);

      procedure Submit
        (Client : Rate_Limiter.Client_IP;
         At_Ms  : Natural)
      is
      begin
         Policy_Monitor.Process_Request
           (Raw_Input    => "status",
            Role         => Policy_Monitor.Admin,
            Cmd          => Policy_Monitor.Status_Command,
            Opt          => Policy_Monitor.No_Option,
            Req          => Allowed_Request,
            Client       => Client,
            Timestamp_Ms => At_Ms,
            Limiter      => Limiter,
            Log          => Log,
            Result       => Result,
            Rate_Result  => Rate_Result,
            Log_Result   => Log_Result);
      end Submit;
   begin
      Audit_Log.Initialize (Log);
      Rate_Limiter.Initialize (Limiter);

      for I in 1 .. Rate_Limiter.Requests_Per_Second loop
         Submit (Client_A, 100 + I);
         pragma Assert (Result = Policy_Decision.Allow);
         pragma Assert (Rate_Result = Rate_Limiter.Within_Limit);
      end loop;

      Submit (Client_A, 999);
      pragma Assert (Result = Policy_Decision.Deny);
      pragma Assert (Rate_Result = Rate_Limiter.Limit_Exceeded);
      pragma Assert (Log_Result = Audit_Log.Stored);
      Audit_Log.Read_At (Log, 11, Rate_Record, Found);
      pragma Assert
        (Found and then Rate_Record.Reason = Audit_Log.Denied_Rate_Limit);
      Put_Line ("Client A request 11 in the window: DENY (rate-limit reason logged)");

      Submit (Client_B, 999);
      pragma Assert (Result = Policy_Decision.Allow);
      pragma Assert (Rate_Result = Rate_Limiter.Within_Limit);
      Put_Line ("Client B request in the same interval: ALLOW (separate quota)");

      Submit (Client_A, 1_101);
      pragma Assert (Result = Policy_Decision.Allow);
      pragma Assert (Rate_Result = Rate_Limiter.Within_Limit);
      Put_Line
        ("Client A after one-second window: ALLOW (quota reset)");
   end Check_Rate_Limit;
begin
   Check ("Empty input", "", True);
   Check ("Allowed input", "PING 192.168.60.5", True);
   Check ("Exactly 256 characters", Valid_256, True);
   Check ("257 characters", Too_Long, False);
   Check ("Disallowed semicolon", Bad_Char, False);

   Check_Monitor
     ("Admin status", "status", Policy_Monitor.Admin,
      Policy_Monitor.Status_Command, Policy_Monitor.No_Option,
      Policy_Decision.Allow);
   Check_Monitor
     ("Viewer status", "status", Policy_Monitor.Viewer,
      Policy_Monitor.Status_Command, Policy_Monitor.No_Option,
      Policy_Decision.Allow);
   Check_Monitor
     ("Operator status", "status", Policy_Monitor.Operator,
      Policy_Monitor.Status_Command, Policy_Monitor.No_Option,
      Policy_Decision.Allow);
   Check_Monitor
     ("Admin audit last 10", "audit --last 10", Policy_Monitor.Admin,
      Policy_Monitor.Audit_Command, Policy_Monitor.Audit_Last_10,
      Policy_Decision.Allow);
   Check_Monitor
     ("Viewer audit last 10", "audit --last 10", Policy_Monitor.Viewer,
      Policy_Monitor.Audit_Command, Policy_Monitor.Audit_Last_10,
      Policy_Decision.Allow);
   Check_Monitor
     ("Operator audit last 20", "audit --last 20", Policy_Monitor.Operator,
      Policy_Monitor.Audit_Command, Policy_Monitor.Audit_Last_20,
      Policy_Decision.Allow);
   Check_Monitor
     ("Admin audit last 20", "audit --last 20", Policy_Monitor.Admin,
      Policy_Monitor.Audit_Command, Policy_Monitor.Audit_Last_20,
      Policy_Decision.Allow);
   Check_Monitor
     ("Admin block IP", "block --ip 192.168.60.5", Policy_Monitor.Admin,
      Policy_Monitor.Block_Command, Policy_Monitor.Block_IP_Option,
      Policy_Decision.Allow);
   Check_Monitor
     ("Admin block zero-octet IP", "block --ip 0.0.0.0",
      Policy_Monitor.Admin, Policy_Monitor.Block_Command,
      Policy_Monitor.Block_IP_Option, Policy_Decision.Allow);
   Check_Monitor
     ("Operator block IP", "block --ip 192.168.60.5",
      Policy_Monitor.Operator, Policy_Monitor.Block_Command,
      Policy_Monitor.Block_IP_Option, Policy_Decision.Allow);
   Check_Monitor
     ("Viewer block IP denied", "block --ip 192.168.60.5",
      Policy_Monitor.Viewer, Policy_Monitor.Block_Command,
      Policy_Monitor.Block_IP_Option, Policy_Decision.Deny);
   Check_Monitor
     ("Admin policy update", "policy --update", Policy_Monitor.Admin,
      Policy_Monitor.Policy_Command, Policy_Monitor.Policy_Update,
      Policy_Decision.Allow);
   Check_Monitor
     ("Admin policy show", "policy --show", Policy_Monitor.Admin,
      Policy_Monitor.Policy_Command, Policy_Monitor.Policy_Show,
      Policy_Decision.Allow);
   Check_Monitor
     ("Operator policy show denied", "policy --show", Policy_Monitor.Operator,
      Policy_Monitor.Policy_Command, Policy_Monitor.Policy_Show,
      Policy_Decision.Deny);
   Check_Monitor
     ("Operator policy update denied", "policy --update",
      Policy_Monitor.Operator, Policy_Monitor.Policy_Command,
      Policy_Monitor.Policy_Update, Policy_Decision.Deny);
   Check_Monitor
     ("Viewer policy update denied", "policy --update",
      Policy_Monitor.Viewer, Policy_Monitor.Policy_Command,
      Policy_Monitor.Policy_Update, Policy_Decision.Deny);
   Check_Monitor
     ("Status with wrong option denied", "status --last 10",
      Policy_Monitor.Admin, Policy_Monitor.Status_Command,
      Policy_Monitor.Audit_Last_10, Policy_Decision.Deny);
   Check_Monitor
     ("Unknown command denied", "restart", Policy_Monitor.Admin,
      Policy_Monitor.Unknown_Command, Policy_Monitor.No_Option,
      Policy_Decision.Deny);
   Check_Monitor
     ("Unknown audit option denied", "audit --all", Policy_Monitor.Admin,
      Policy_Monitor.Audit_Command, Policy_Monitor.Invalid_Option,
      Policy_Decision.Deny);
   Check_Monitor
     ("Mismatched audit mapping denied", "audit --all", Policy_Monitor.Admin,
      Policy_Monitor.Audit_Command, Policy_Monitor.Audit_Last_10,
      Policy_Decision.Deny);
   Check_Monitor
     ("Mismatched command mapping denied", "status", Policy_Monitor.Admin,
      Policy_Monitor.Block_Command, Policy_Monitor.Block_IP_Option,
      Policy_Decision.Deny);
   Check_Monitor
     ("Malformed block IP denied", "block --ip 999.1.1.1",
      Policy_Monitor.Admin, Policy_Monitor.Block_Command,
      Policy_Monitor.Block_IP_Option, Policy_Decision.Deny);
   Check_Monitor
     ("Malformed block syntax denied", "block --ip 192.168.1",
      Policy_Monitor.Admin, Policy_Monitor.Block_Command,
      Policy_Monitor.Block_IP_Option, Policy_Decision.Deny);
   Check_Monitor
     ("Leading-zero IPv4 octet denied", "block --ip 192.168.01.5",
      Policy_Monitor.Admin, Policy_Monitor.Block_Command,
      Policy_Monitor.Block_IP_Option, Policy_Decision.Deny);
   Check_Monitor
     ("Invalid characters denied first", Bad_Char, Policy_Monitor.Admin,
      Policy_Monitor.Status_Command, Policy_Monitor.No_Option,
      Policy_Decision.Deny);
   Check_Monitor
     ("Overlong request denied first", Too_Long, Policy_Monitor.Admin,
      Policy_Monitor.Status_Command, Policy_Monitor.No_Option,
      Policy_Decision.Deny);
   Check_Monitor
     ("R7 denial remains effective", "status", Policy_Monitor.Admin,
      Policy_Monitor.Status_Command, Policy_Monitor.No_Option,
      Policy_Decision.Deny, R7_Denied_Request);

   Check_Audit_Saturation;
   Check_Rate_Limit;
   Put_Line ("M1-M4 monitor tests passed.");
end Policy_Monitor_Test;
