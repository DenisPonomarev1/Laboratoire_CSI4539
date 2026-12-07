package Audit_Log with SPARK_Mode => On is
   Capacity : constant Positive := 256;

   subtype Slot_Index is Natural range 0 .. Capacity - 1;
   subtype Entry_Count is Natural range 0 .. Capacity;
   subtype Entry_Position is Positive range 1 .. Capacity;

   type Decision_Kind is (Allowed, Denied);
   type Decision_Reason is
     (Allowed_By_Policy,
      Denied_Invalid_Input,
      Denied_Command_Mismatch,
      Denied_Not_Whitelisted,
      Denied_Unauthorized_Role,
      Denied_Rate_Limit,
      Denied_Rate_Clock,
      Denied_Client_Table_Full,
      Denied_By_R7);

   type Audit_Entry is record
      Timestamp_Ms : Natural := 0;
      Decision     : Decision_Kind := Denied;
      Reason       : Decision_Reason := Denied_Invalid_Input;
   end record;

   type Append_Result is (Stored, Overflow_Signaled);

   type Queue is limited private;

   function Size (Log : Queue) return Entry_Count
   with
     Global => null;

   function Overflowed (Log : Queue) return Boolean
   with
     Global => null;

   procedure Initialize (Log : out Queue)
   with
     Global => null,
     Post => Size (Log) = 0 and then not Overflowed (Log);

   procedure Append
     (Log       : in out Queue;
      Item      : in Audit_Entry;
      Outcome   : out Append_Result)
   with
     Global => null,
     Depends => (Log => (Log, Item), Outcome => Log),
     Post =>
       Size (Log) <= Capacity
       and then
         (if Outcome = Overflow_Signaled
          then Size (Log) = Capacity and then Overflowed (Log));

   procedure Read_At
     (Log      : in Queue;
      Position : in Entry_Position;
      Item     : out Audit_Entry;
      Found    : out Boolean)
   with
     Global => null,
     Depends => (Item => (Log, Position), Found => (Log, Position)),
     Pre => Position <= Size (Log),
     Post => Found;

private
   type Entry_Array is array (Slot_Index) of Audit_Entry;

   type Queue is limited record
      Head          : Slot_Index := 0;
      Count         : Entry_Count := 0;
      Entries       : Entry_Array := (others => (others => <>));
      Has_Overflowed : Boolean := False;
   end record;
end Audit_Log;
