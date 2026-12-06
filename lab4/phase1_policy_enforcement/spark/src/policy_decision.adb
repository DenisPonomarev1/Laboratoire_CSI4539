package body Policy_Decision with SPARK_Mode => On is

   function Decide (Req : Request) return Decision is
   begin
      if In_Policy (Req) then
         return Allow;
      else
         return Deny;
      end if;
   end Decide;

end Policy_Decision;