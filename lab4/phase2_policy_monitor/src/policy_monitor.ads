with Audit_Log;
with Policy_Decision;
with Rate_Limiter;
with Validator;

use type Policy_Decision.Decision;
use type Rate_Limiter.Check_Result;

package Policy_Monitor with SPARK_Mode => On is
   type User_Role is (Admin, Operator, Viewer, Unknown_Role);
   type Command is
     (Status_Command, Audit_Command, Block_Command, Policy_Command,
      Unknown_Command);
   type Command_Option is
     (No_Option,
      Audit_Last_10,
      Audit_Last_20,
      Block_IP_Option,
      Policy_Show,
      Policy_Update,
      Invalid_Option);

   function Is_Valid_Input (Raw_Input : String) return Boolean
   is
     (Raw_Input'Length <= Validator.Max_Length
      and then Validator.Is_Allowed_Input (Raw_Input))
   with
     Global => null,
     Post => Is_Valid_Input'Result =
       (Raw_Input'Length <= Validator.Max_Length
        and then Validator.Is_Allowed_Input (Raw_Input));

   function Is_Whitelisted
     (Cmd : Command; Opt : Command_Option) return Boolean
   is
     ((Cmd = Status_Command and then Opt = No_Option)
       or else
       (Cmd = Audit_Command
        and then (Opt = Audit_Last_10 or else Opt = Audit_Last_20))
       or else (Cmd = Block_Command and then Opt = Block_IP_Option)
       or else
       (Cmd = Policy_Command
        and then (Opt = Policy_Show or else Opt = Policy_Update)))
   with
     Global => null;

   function Matches_Enum
     (Raw_Input : String; Cmd : Command; Opt : Command_Option) return Boolean
   with
     Global => null;

   function Role_Is_Authorized
     (Role : User_Role; Cmd : Command) return Boolean
   is
     (Role = Admin
       or else
         ((Cmd = Status_Command or else Cmd = Audit_Command)
          and then (Role = Operator or else Role = Viewer))
       or else (Cmd = Block_Command and then Role = Operator))
   with
     Global => null;

   procedure Process_Request
     (Raw_Input : String;
       Role      : User_Role;
       Cmd       : Command;
       Opt       : Command_Option;
       Req       : Policy_Decision.Request;
       Client    : Rate_Limiter.Client_IP;
       Timestamp_Ms : Natural;
       Limiter   : in out Rate_Limiter.State;
       Log       : in out Audit_Log.Queue;
       Result    : out Policy_Decision.Decision;
       Rate_Result : out Rate_Limiter.Check_Result;
       Log_Result : out Audit_Log.Append_Result)
   with
     Global => null,
     Depends =>
       (Limiter => (Limiter, Client, Timestamp_Ms),
        Log =>
          (Log, Limiter, Raw_Input, Role, Cmd, Opt, Req, Timestamp_Ms, Client),
        Result =>
          (Limiter, Raw_Input, Role, Cmd, Opt, Req, Client, Timestamp_Ms),
        Rate_Result => (Limiter, Client, Timestamp_Ms),
        Log_Result => Log),
     Post =>
        (if Rate_Result /= Rate_Limiter.Within_Limit
         or else not Is_Valid_Input (Raw_Input)
         or else not Matches_Enum (Raw_Input, Cmd, Opt)
         or else not Is_Whitelisted (Cmd, Opt)
         or else not Role_Is_Authorized (Role, Cmd)
         then Result = Policy_Decision.Deny);
end Policy_Monitor;
