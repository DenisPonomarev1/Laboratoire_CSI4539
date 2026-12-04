package body Policy_Decision with SPARK_Mode => On is

   function Decide (Req : Request) return Decision is
   begin
      if (Req.State = New_Flow
          and then Req.Proto = ICMP
          and then Req.Src = HostA_10_9_0_5
          and then Req.Dst = Host1_192_168_60_5
          and then Req.Dst_Port = 0)
        or else
        (Req.State = Established_Flow or else Req.State = Related_Flow)
      then
         return Allow;
      else
         return Deny;
      end if;
   end Decide;

end Policy_Decision;
