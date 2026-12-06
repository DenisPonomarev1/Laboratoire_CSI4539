with Ada.Text_IO; use Ada.Text_IO;
with Validator;
with Policy_Decision;
with Policy_Monitor;

use type Policy_Decision.Decision;

procedure M1_Validation_Test with SPARK_Mode => Off is
   Valid_256 : constant String (1 .. 256) := (others => 'A');
   Too_Long  : constant String (1 .. 257) := (others => 'A');
   Bad_Char  : constant String := "PING; something";
   Allowed_Request : constant Policy_Decision.Request :=
     (Src      => Policy_Decision.HostA_10_9_0_5,
      Dst      => Policy_Decision.Host1_192_168_60_5,
      Proto    => Policy_Decision.ICMP,
      Dst_Port => 0,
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
begin
   Check ("Empty input", "", True);
   Check ("Allowed input", "PING 192.168.60.5", True);
   Check ("Exactly 256 characters", Valid_256, True);
   Check ("257 characters", Too_Long, False);
   Check ("Disallowed semicolon", Bad_Char, False);

   pragma Assert
     (Policy_Monitor.Process_Request
        ("PING 192.168.60.5", Allowed_Request) = Policy_Decision.Allow);
   Put_Line ("Valid request reaches R7 decision: ALLOW");

   pragma Assert
     (Policy_Monitor.Process_Request
        (Valid_256, Allowed_Request) = Policy_Decision.Allow);
   Put_Line ("256-character request passes validation: ALLOW");

   pragma Assert
     (Policy_Monitor.Process_Request
        (Bad_Char, Allowed_Request) = Policy_Decision.Deny);
   Put_Line ("Invalid characters rejected before R7 decision: DENY");

   pragma Assert
     (Policy_Monitor.Process_Request
        (Too_Long, Allowed_Request) = Policy_Decision.Deny);
   Put_Line ("Overlong request rejected before R7 decision: DENY");

   Put_Line ("M1 validation tests passed.");
end M1_Validation_Test;
