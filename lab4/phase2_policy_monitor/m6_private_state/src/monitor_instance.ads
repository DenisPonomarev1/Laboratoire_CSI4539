with Policy_Decision;
with Policy_Monitor;

use type Policy_Decision.Decision;

package Monitor_Instance with SPARK_Mode => On is
   type Policy_Profile is (Baseline_Profile, Tightened_Block_Admin_Only);

   type Instance_State is private;

   procedure Initialize
     (State   : out Instance_State;
      Profile : in Policy_Profile := Baseline_Profile)
   with
     Global => null,
     Post =>
       Is_Initialized (State)
       and then Current_Profile (State) = Profile
       and then Requests_Processed (State) = 0
       and then Last_Decision (State) = Policy_Decision.Deny;

   function Is_Initialized (State : Instance_State) return Boolean
   with
     Global => null;

   function Current_Profile (State : Instance_State) return Policy_Profile
   with
     Global => null;

   function Requests_Processed (State : Instance_State) return Natural
   with
     Global => null;

   function Last_Decision
     (State : Instance_State) return Policy_Decision.Decision
   with
     Global => null;

   procedure Set_Profile
     (State   : in out Instance_State;
      Profile : in Policy_Profile)
   with
     Global => null,
     Depends => (State => (State, Profile)),
     Pre => Is_Initialized (State),
     Post => Current_Profile (State) = Profile;

   procedure Evaluate
     (State     : in out Instance_State;
      Raw_Input : String;
      Role      : Policy_Monitor.User_Role;
      Cmd       : Policy_Monitor.Command;
      Opt       : Policy_Monitor.Command_Option;
      Req       : Policy_Decision.Request;
      Result    : out Policy_Decision.Decision)
   with
     Global => null,
     Depends =>
       (State  => (State, Raw_Input, Role, Cmd, Opt, Req),
        Result => (State, Raw_Input, Role, Cmd, Opt, Req)),
     Post =>
       Last_Decision (State) = Result
       and then
       (if not Is_Initialized (State'Old)
        then Result = Policy_Decision.Deny);

private
   type Instance_State is record
      Initialized : Boolean := False;
      Profile     : Policy_Profile := Baseline_Profile;
      Processed   : Natural := 0;
      Last        : Policy_Decision.Decision := Policy_Decision.Deny;
   end record;
end Monitor_Instance;
