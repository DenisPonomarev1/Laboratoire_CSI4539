with Ada.Text_IO; use Ada.Text_IO;
with Validator;

procedure M1_Validation_Test with SPARK_Mode => Off is
   Valid_256 : constant String (1 .. 256) := (others => 'A');
   Too_Long  : constant String (1 .. 257) := (others => 'A');
   Bad_Char  : constant String := "PING; something";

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
   Put_Line ("M1 validation tests passed.");
end M1_Validation_Test;
