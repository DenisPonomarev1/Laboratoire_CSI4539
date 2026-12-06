with Validator;

package body Policy_Monitor with SPARK_Mode => On is
   function Process_Request
     (Raw_Input : String;
      Req       : Policy_Decision.Request)
      return Policy_Decision.Decision
   is
   begin
      if not Is_Valid_Input (Raw_Input) then
         return Policy_Decision.Deny;
      end if;

      return Policy_Decision.Decide (Req);
   end Process_Request;
end Policy_Monitor;
