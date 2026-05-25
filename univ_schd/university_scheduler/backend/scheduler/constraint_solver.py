try:
    from ortools.sat.python import cp_model
    OR_TOOLS_AVAILABLE = True
except ImportError:
    OR_TOOLS_AVAILABLE = False
    import logging
    logging.warning("OR-Tools not available. Scheduler will return mock data.")

from typing import List, Dict, Any
from models.input_models import Professor, Module, StudentClass
import logging

logger = logging.getLogger(__name__)

class TimetableScheduler:
    def __init__(self, professors: List[Professor], modules: List[Module], 
                 classes: List[StudentClass]):
        self.professors = {p.id: p for p in professors}
        self.modules = {m.id: m for m in modules}
        self.classes = {c.id: c for c in classes}
        
        # Time configuration
        self.days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday']
        self.time_slots = list(range(8, 19))  # 8:00 to 18:00 (end time)
        
        if OR_TOOLS_AVAILABLE:
            self.model = cp_model.CpModel()
            self.sessions = {}
        
    def solve(self) -> Dict[str, Any]:
        """Main solving method"""
        if not OR_TOOLS_AVAILABLE:
            return self._mock_solve()

        try:
            # Create variables
            self._create_variables()
            
            # Add constraints
            self._add_hard_constraints()
            
            # Add optimization objectives
            self._add_soft_constraints()
            
            # Solve
            solver = cp_model.CpSolver()
            solver.parameters.max_time_in_seconds = 60.0
            status = solver.Solve(self.model)
            
            if status == cp_model.OPTIMAL or status == cp_model.FEASIBLE:
                return self._extract_solution(solver)
            else:
                return {
                    "success": False,
                    "message": "Could not find a valid schedule. Try relaxing some constraints or adding more availability."
                }
                
        except Exception as e:
            logger.error(f"Error in solver: {str(e)}")
            return {"success": False, "message": f"Solver error: {str(e)}"}
    
    def _mock_solve(self) -> Dict[str, Any]:
        """Return a mock schedule when OR-Tools is not available"""
        schedule = []
        day_idx = 0
        time_slot = 8
        
        for module in self.modules.values():
            professor = self.professors[module.professor_id]
            
            for session_num in range(module.sessions_per_week):
                for class_id in module.class_ids:
                    cls = self.classes[class_id]
                    
                    # Round-robin scheduling
                    current_day = self.days[day_idx % len(self.days)]
                    start_h = time_slot
                    end_h = time_slot + int(module.duration_hours)
                    
                    if end_h > 18:
                        time_slot = 8
                        day_idx += 1
                        current_day = self.days[day_idx % len(self.days)]
                        start_h = time_slot
                        end_h = time_slot + int(module.duration_hours)
                    
                    session = {
                        "module_id": module.id,
                        "module_name": module.name,
                        "professor_id": professor.id,
                        "professor_name": professor.name,
                        "class_id": class_id,
                        "class_name": cls.name,
                        "day": current_day,
                        "start_time": f"{start_h:02d}:00",
                        "end_time": f"{end_h:02d}:00",
                        "room_id": "Virtual Room"
                    }
                    schedule.append(session)
                    
                    time_slot += int(module.duration_hours)
        
        return {
            "success": True,
            "schedule": schedule,
            "metrics": {
                "total_sessions": len(schedule),
                "average_professor_working_days": 1.0,
                "professors_count": len(self.professors),
                "modules_count": len(self.modules),
                "classes_count": len(self.classes)
            },
            "message": "Generated using MOCK solver (OR-Tools not available on this Python version)"
        }

    def _create_variables(self):
        """Create decision variables for each session"""
        for module_id, module in self.modules.items():
            duration_slots = int(module.duration_hours) 
            # We assume duration is integer hours for simplicity in this grid
            # If not, we'd need finer granularity (e.g. 30min slots)
            
            for session_num in range(module.sessions_per_week):
                for day_idx, day in enumerate(self.days):
                    # We need to ensure the session fits within the day
                    # e.g. if duration is 2 hours, we can't start at 18:00
                    for time_slot in self.time_slots:
                        if time_slot + duration_slots > self.time_slots[-1] + 1:
                            continue
                            
                        # Binary variable: is this session scheduled at this start time?
                        var_name = f"{module_id}_s{session_num}_d{day_idx}_t{time_slot}"
                        self.sessions[var_name] = self.model.NewBoolVar(var_name)
    
    def _add_hard_constraints(self):
        """Add mandatory constraints that must be satisfied"""
        
        # Constraint 1: Each session must be scheduled exactly once
        for module_id, module in self.modules.items():
            duration_slots = int(module.duration_hours)
            
            for session_num in range(module.sessions_per_week):
                session_vars = []
                for day_idx in range(len(self.days)):
                    for time_slot in self.time_slots:
                        if time_slot + duration_slots > self.time_slots[-1] + 1:
                            continue
                        var_name = f"{module_id}_s{session_num}_d{day_idx}_t{time_slot}"
                        session_vars.append(self.sessions[var_name])
                
                if not session_vars:
                    raise ValueError(f"No valid slots for module {module.name}")
                
                self.model.Add(sum(session_vars) == 1)
        
        # Constraint 2: No professor conflicts
        # A professor cannot teach two classes at the same time
        # We need to look at all time slots occupied by a session, not just the start time
        for day_idx in range(len(self.days)):
            for time_slot in self.time_slots:
                # Identify all variables that *cover* this time slot
                active_vars_for_prof = {} # prof_id -> list of vars covering this slot
                
                for var_name, var in self.sessions.items():
                    # Parse variable name: module_id_sX_dY_tZ
                    parts = var_name.split('_')
                    # module_id might contain underscores, so join back except last 3
                    mod_id = '_'.join(parts[:-3])
                    s_idx = parts[-3] # sX
                    d_idx = int(parts[-2][1:]) # dY -> Y
                    t_start = int(parts[-1][1:]) # tZ -> Z
                    
                    if d_idx != day_idx:
                        continue
                        
                    module = self.modules[mod_id]
                    duration = int(module.duration_hours)
                    
                    # If this session starts at t_start and lasts duration, does it cover time_slot?
                    if t_start <= time_slot < t_start + duration:
                        prof_id = module.professor_id
                        if prof_id not in active_vars_for_prof:
                            active_vars_for_prof[prof_id] = []
                        active_vars_for_prof[prof_id].append(var)
                
                # Add constraints: sum(vars) <= 1 for each prof
                for prof_id, vars_list in active_vars_for_prof.items():
                    if len(vars_list) > 1:
                        self.model.Add(sum(vars_list) <= 1)

        # Constraint 3: No class/student_group conflicts
        for day_idx in range(len(self.days)):
            for time_slot in self.time_slots:
                active_vars_for_class = {} # class_id -> list of vars covering this slot
                
                for var_name, var in self.sessions.items():
                    parts = var_name.split('_')
                    mod_id = '_'.join(parts[:-3])
                    s_idx = parts[-3]
                    d_idx = int(parts[-2][1:])
                    t_start = int(parts[-1][1:])
                    
                    if d_idx != day_idx:
                        continue
                    
                    module = self.modules[mod_id]
                    duration = int(module.duration_hours)
                    
                    if t_start <= time_slot < t_start + duration:
                        for class_id in module.class_ids:
                            if class_id not in active_vars_for_class:
                                active_vars_for_class[class_id] = []
                            active_vars_for_class[class_id].append(var)
                
                for class_id, vars_list in active_vars_for_class.items():
                    if len(vars_list) > 1:
                        self.model.Add(sum(vars_list) <= 1)
        
        # Constraint 4: Unavailable slots for professors
        for prof_id, prof in self.professors.items():
            if not prof.unavailable_slots:
                continue
                
            prof_modules = [m for m in self.modules.values() if m.professor_id == prof_id]
            if not prof_modules:
                continue

            for day_name, slots in prof.unavailable_slots.items():
                if day_name not in self.days:
                    continue
                day_idx = self.days.index(day_name)
                
                for slot_str in slots:
                    # Parse slot string "HH:MM" -> int hour
                    # Assuming format "09:00" or "9:00"
                    try:
                        slot_hour = int(slot_str.split(':')[0])
                    except:
                        continue
                        
                    # Find all session vars for this prof on this day that would cover this slot
                    for module in prof_modules:
                        duration = int(module.duration_hours)
                        for session_num in range(module.sessions_per_week):
                            for start_time in self.time_slots:
                                # Check if var exists
                                var_name = f"{module.id}_s{session_num}_d{day_idx}_t{start_time}"
                                if var_name in self.sessions:
                                    # If session starts at start_time and lasts duration,
                                    # does it overlap with slot_hour?
                                    if start_time <= slot_hour < start_time + duration:
                                        # This specific start time is forbidden
                                        self.model.Add(self.sessions[var_name] == 0)

    def _add_soft_constraints(self):
        """Add optimization objectives"""
        
        # Objective 1: Minimize gaps for classes (students don't like waiting)
        # This is complex to model perfectly in CP-SAT without exploding variables
        # Simplified version: Penalize if a class has sessions separated by > 1 hour
        # Or even simpler: Prefer earlier slots (compact schedule)
        
        # Let's try to minimize total end_time of sessions (compact schedule towards morning)
        # And reward preferred days for professors.
        
        objective_terms = []
        
        # 1. Prefer earlier times (coeff 1)
        for var_name, var in self.sessions.items():
            parts = var_name.split('_')
            t_start = int(parts[-1][1:])
            objective_terms.append(var * t_start)
            
        # 2. Minimize professor working days (coeff 100 per day)
        # We want to group sessions.
        
        # 3. Respect preferred days (Reward -50)
        for prof_id, prof in self.professors.items():
            if not prof.preferred_days:
                continue
                
            prof_modules = [m for m in self.modules.values() if m.professor_id == prof_id]
            for day_name in prof.preferred_days:
                if day_name not in self.days:
                    continue
                day_idx = self.days.index(day_name)
                
                # Boost any session on this day for this prof
                for module in prof_modules:
                    for session_num in range(module.sessions_per_week):
                        for time_slot in self.time_slots:
                             var_name = f"{module.id}_s{session_num}_d{day_idx}_t{time_slot}"
                             if var_name in self.sessions:
                                 # We subtract from minimization objective (reward)
                                 objective_terms.append(self.sessions[var_name] * -20)

        # Minimize sum
        self.model.Minimize(sum(objective_terms))

    def _extract_solution(self, solver) -> Dict[str, Any]:
        """Extract the solution from the solver"""
        schedule = []
        
        for var_name, var in self.sessions.items():
            if solver.Value(var) == 1:
                # Parse variable name: module_id_sX_dY_tZ
                parts = var_name.split('_')
                module_id = '_'.join(parts[:-3])
                day_idx = int(parts[-2][1:])
                time_slot = int(parts[-1][1:])
                
                module = self.modules[module_id]
                professor = self.professors[module.professor_id]
                
                for class_id in module.class_ids:
                    cls = self.classes[class_id]
                    
                    start_h = time_slot
                    end_h = time_slot + int(module.duration_hours)
                    
                    session = {
                        "module_id": module_id,
                        "module_name": module.name,
                        "professor_id": professor.id,
                        "professor_name": professor.name,
                        "class_id": class_id,
                        "class_name": cls.name,
                        "day": self.days[day_idx],
                        "start_time": f"{start_h:02d}:00",
                        "end_time": f"{end_h:02d}:00",
                        "room_id": None # Room assignment logic can be added later
                    }
                    schedule.append(session)
        
        # Calculate metrics
        metrics = self._calculate_metrics(schedule)
        
        return {
            "success": True,
            "schedule": schedule,
            "metrics": metrics
        }
    
    def _calculate_metrics(self, schedule: List[Dict]) -> Dict:
        """Calculate quality metrics for the schedule"""
        
        # Count professor working days
        prof_days = {}
        for session in schedule:
            prof_id = session['professor_id']
            day = session['day']
            if prof_id not in prof_days:
                prof_days[prof_id] = set()
            prof_days[prof_id].add(day)
        
        avg_working_days = sum(len(days) for days in prof_days.values()) / len(prof_days) if prof_days else 0
        
        return {
            "total_sessions": len(schedule),
            "average_professor_working_days": round(avg_working_days, 2),
            "professors_count": len(self.professors),
            "modules_count": len(self.modules),
            "classes_count": len(self.classes)
        }
# _r:5a8a3c88
