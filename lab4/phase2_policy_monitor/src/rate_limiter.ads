package Rate_Limiter with SPARK_Mode => On is
   Requests_Per_Second : constant Positive := 10;
   Window_Length_Ms    : constant Positive := 1_000;
   Client_Capacity     : constant Positive := 256;

   subtype Octet is Natural range 0 .. 255;
   type Client_IP is array (Positive range 1 .. 4) of Octet;

   type Check_Result is
     (Within_Limit, Limit_Exceeded, Clock_Reversed, Client_Table_Full);

   type State is limited private;

   procedure Initialize (Limiter : out State)
   with
     Global => null;

   procedure Check_Request
     (Limiter   : in out State;
      Client    : in Client_IP;
      Now_Ms    : in Natural;
      Outcome   : out Check_Result)
   with
     Global => null,
     Depends => (Limiter => (Limiter, Client, Now_Ms),
                 Outcome => (Limiter, Client, Now_Ms));

private
   subtype Client_Count is Natural range 0 .. Requests_Per_Second;
   subtype Slot_Index is Positive range 1 .. Client_Capacity;

   type Client_Record is record
      Active       : Boolean := False;
      Address      : Client_IP := (others => 0);
      Window_Start : Natural := 0;
      Count        : Client_Count := 0;
   end record;

   type Client_Table is array (Slot_Index) of Client_Record;

   type State is limited record
      Clients : Client_Table := (others => (others => <>));
   end record;
end Rate_Limiter;
