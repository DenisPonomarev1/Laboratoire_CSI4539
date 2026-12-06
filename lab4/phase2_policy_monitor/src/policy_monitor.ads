with Policy_Decision;
with Validator;

use type Policy_Decision.Decision;

package Policy_Monitor with SPARK_Mode => On is
   function Is_Valid_Input (Raw_Input : String) return Boolean
   is
     (Raw_Input'Length <= Validator.Max_Length
      and then Validator.Is_Allowed_Input (Raw_Input))
   with
     Global => null,
     Post => Is_Valid_Input'Result =
       (Raw_Input'Length <= Validator.Max_Length
        and then Validator.Is_Allowed_Input (Raw_Input));

   function Process_Request
     (Raw_Input : String;
      Req       : Policy_Decision.Request)
      return Policy_Decision.Decision
   with
     Global => null,
     Depends => (Process_Request'Result => (Raw_Input, Req)),
     Post =>
       (if Raw_Input'Length > Validator.Max_Length
          or else not Is_Valid_Input (Raw_Input)
        then Process_Request'Result = Policy_Decision.Deny);
end Policy_Monitor;
