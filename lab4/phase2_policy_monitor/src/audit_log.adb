package body Audit_Log with SPARK_Mode => On is
   procedure Initialize (Log : out Queue) is
   begin
      Log.Head := 0;
      Log.Count := 0;
      Log.Entries := (others => (others => <>));
      Log.Has_Overflowed := False;
   end Initialize;

   procedure Append
     (Log       : in out Queue;
      Item      : in Audit_Entry;
      Outcome   : out Append_Result)
   is
      Tail : Slot_Index;
   begin
      if Log.Count < Capacity then
         Tail := Slot_Index ((Log.Head + Log.Count) mod Capacity);
         Log.Entries (Tail) := Item;
         Log.Count := Log.Count + 1;
         Outcome := Stored;
      else
         Log.Entries (Log.Head) := Item;
         Log.Head := Slot_Index ((Log.Head + 1) mod Capacity);
         Log.Has_Overflowed := True;
         Outcome := Overflow_Signaled;
      end if;
   end Append;

   function Size (Log : Queue) return Entry_Count is (Log.Count);

   function Overflowed (Log : Queue) return Boolean is
     (Log.Has_Overflowed);

   procedure Read_At
     (Log      : in Queue;
      Position : in Entry_Position;
      Item     : out Audit_Entry;
      Found    : out Boolean)
   is
      Index : Slot_Index;
   begin
      Found := Position <= Log.Count;
      Item := (others => <>);
      if Found then
         Index :=
           Slot_Index ((Log.Head + Position - 1) mod Capacity);
         Item := Log.Entries (Index);
      end if;
   end Read_At;
end Audit_Log;
