with Audit_Log;
with Rate_Limiter;
with Validator;

use type Rate_Limiter.Check_Result;

package body Policy_Monitor with SPARK_Mode => On is
   function Is_IPv4_Address (Address : String) return Boolean is
      Octet_Count : Natural range 0 .. 3 := 0;
      Digit_Count : Natural range 0 .. 3 := 0;
      Octet_Value : Natural range 0 .. 255 := 0;
   begin
      if Address'Length = 0 then
         return False;
      end if;

      for I in Address'Range loop
         if Address (I) in '0' .. '9' then
            if Digit_Count = 3
              or else (Digit_Count > 0 and then Octet_Value = 0)
            then
               return False;
            end if;

            declare
               Digit : constant Natural :=
                 Character'Pos (Address (I)) - Character'Pos ('0');
            begin
               if Octet_Value > 25
                 or else (Octet_Value = 25 and then Digit > 5)
               then
                  return False;
               end if;
               Octet_Value := Octet_Value * 10 + Digit;
               Digit_Count := Digit_Count + 1;
            end;
         elsif Address (I) = '.' then
            if Digit_Count = 0 or else Octet_Count = 3 then
               return False;
            end if;
            Octet_Count := Octet_Count + 1;
            Digit_Count := 0;
            Octet_Value := 0;
         else
            return False;
         end if;
      end loop;

      return Octet_Count = 3 and then Digit_Count > 0;
   end Is_IPv4_Address;

   function Matches_Enum
     (Raw_Input : String; Cmd : Command; Opt : Command_Option) return Boolean
   is
      Block_Prefix : constant String := "block --ip ";
   begin
      case Cmd is
         when Status_Command =>
            return Opt = No_Option and then Raw_Input = "status";
         when Audit_Command =>
            return
              (Opt = Audit_Last_10 and then Raw_Input = "audit --last 10")
              or else
              (Opt = Audit_Last_20 and then Raw_Input = "audit --last 20");
         when Block_Command =>
            return Opt = Block_IP_Option
              and then Raw_Input'Length > Block_Prefix'Length
              and then Raw_Input
                (Raw_Input'First ..
                   Raw_Input'First + Block_Prefix'Length - 1) = Block_Prefix
              and then Is_IPv4_Address
                (Raw_Input
                   (Raw_Input'First + Block_Prefix'Length ..
                    Raw_Input'Last));
         when Policy_Command =>
            return
              (Opt = Policy_Show and then Raw_Input = "policy --show")
              or else
              (Opt = Policy_Update and then Raw_Input = "policy --update");
         when Unknown_Command =>
            return False;
      end case;
   end Matches_Enum;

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
   is
      Reason         : Audit_Log.Decision_Reason;
   begin
      Rate_Limiter.Check_Request
        (Limiter, Client, Timestamp_Ms, Rate_Result);

      if Rate_Result = Rate_Limiter.Limit_Exceeded then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Rate_Limit;
      elsif Rate_Result = Rate_Limiter.Clock_Reversed then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Rate_Clock;
      elsif Rate_Result = Rate_Limiter.Client_Table_Full then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Client_Table_Full;
      elsif not Is_Valid_Input (Raw_Input) then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Invalid_Input;
      elsif not Matches_Enum (Raw_Input, Cmd, Opt) then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Command_Mismatch;
      elsif not Is_Whitelisted (Cmd, Opt) then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Not_Whitelisted;
      elsif not Role_Is_Authorized (Role, Cmd) then
         Result := Policy_Decision.Deny;
         Reason := Audit_Log.Denied_Unauthorized_Role;
      else
         Result := Policy_Decision.Decide (Req);
         if Result = Policy_Decision.Allow then
            Reason := Audit_Log.Allowed_By_Policy;
         else
            Reason := Audit_Log.Denied_By_R7;
         end if;
      end if;

      Audit_Log.Append
        (Log,
         (Timestamp_Ms => Timestamp_Ms,
          Decision     =>
            (if Result = Policy_Decision.Allow
             then Audit_Log.Allowed
             else Audit_Log.Denied),
          Reason       => Reason),
         Log_Result);
   end Process_Request;
end Policy_Monitor;
