package body Rate_Limiter with SPARK_Mode => On is
   procedure Initialize (Limiter : out State) is
   begin
      Limiter.Clients := (others => (others => <>));
   end Initialize;

   procedure Check_Request
     (Limiter   : in out State;
      Client    : in Client_IP;
      Now_Ms    : in Natural;
      Outcome   : out Check_Result)
   is
      Matching_Slot : Slot_Index := Slot_Index'First;
      Available_Slot : Slot_Index := Slot_Index'First;
      Has_Match     : Boolean := False;
      Has_Available : Boolean := False;
   begin
      for I in Slot_Index loop
         if Limiter.Clients (I).Active
           and then Limiter.Clients (I).Address = Client
         then
            Matching_Slot := I;
            Has_Match := True;
            exit;
         end if;

         if not Limiter.Clients (I).Active then
            if not Has_Available then
               Available_Slot := I;
               Has_Available := True;
            end if;
         elsif Now_Ms >= Limiter.Clients (I).Window_Start
           and then
             Now_Ms - Limiter.Clients (I).Window_Start >= Window_Length_Ms
         then
            if not Has_Available then
               Available_Slot := I;
               Has_Available := True;
            end if;
         end if;
      end loop;

      if Has_Match then
         if Now_Ms < Limiter.Clients (Matching_Slot).Window_Start then
            Outcome := Clock_Reversed;
         elsif
           Now_Ms - Limiter.Clients (Matching_Slot).Window_Start
             >= Window_Length_Ms
         then
            Limiter.Clients (Matching_Slot).Window_Start := Now_Ms;
            Limiter.Clients (Matching_Slot).Count := 1;
            Outcome := Within_Limit;
         elsif Limiter.Clients (Matching_Slot).Count < Requests_Per_Second
         then
            Limiter.Clients (Matching_Slot).Count :=
              Limiter.Clients (Matching_Slot).Count + 1;
            Outcome := Within_Limit;
         else
            Outcome := Limit_Exceeded;
         end if;
      elsif Has_Available then
         Limiter.Clients (Available_Slot) :=
           (Active       => True,
            Address      => Client,
            Window_Start => Now_Ms,
            Count        => 1);
         Outcome := Within_Limit;
      else
         Outcome := Client_Table_Full;
      end if;
   end Check_Request;
end Rate_Limiter;
