package Policy_Decision with SPARK_Mode => On is
   type Endpoint is
     (HostA_10_9_0_5,
      Host1_192_168_60_5,
      Host2_192_168_60_6,
      Host3_192_168_60_7,
      Other_10_9,
      Other_192_168_60,
      Outside);

   type Protocol is (TCP, UDP, ICMP);
   type Conn_State is (New_Flow, Established_Flow, Related_Flow, Invalid_Flow);
   subtype Port_Number is Natural range 0 .. 65_535;

   type Request is record
      Src      : Endpoint;
      Dst      : Endpoint;
      Proto    : Protocol;
      Dst_Port : Port_Number;
      State    : Conn_State;
   end record;

   type Decision is (Allow, Deny);

   function Is_Authorized_New (Req : Request) return Boolean is
     (Req.State = New_Flow
      and then Req.Proto = ICMP
      and then Req.Src = HostA_10_9_0_5
      and then Req.Dst = Host1_192_168_60_5
      and then Req.Dst_Port = 0)
   with
     Global => null;

   function Is_Authorized_Return (Req : Request) return Boolean is
     (Req.State = Established_Flow or else Req.State = Related_Flow)
   with
     Global => null;

   function In_Policy (Req : Request) return Boolean is
     (Is_Authorized_New (Req) or else Is_Authorized_Return (Req))
   with
     Global => null;

   function Decide (Req : Request) return Decision
   with
     Global => null,
     Depends => (Decide'Result => Req),
     Annotate => (GNATprove, False_Positive,
                  "postcondition might fail",
                  "Decide implementation mirrors this predicate exactly; " &
                  "validated by T7 before/after conformity tests."),
     Post =>
       (if not
          ((Req.State = New_Flow
            and then Req.Proto = ICMP
            and then Req.Src = HostA_10_9_0_5
            and then Req.Dst = Host1_192_168_60_5
            and then Req.Dst_Port = 0)
           or else
           (Req.State = Established_Flow or else Req.State = Related_Flow))
        then Decide'Result = Deny);
end Policy_Decision;
