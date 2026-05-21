from pydantic import BaseModel
from typing import List, Dict, Optional

class Professor(BaseModel):
    id: str
    name: str
    module_ids: List[str]
    unavailable_slots: Dict[str, List[str]] = {}
    max_hours_per_day: int = 8
    preferred_days: List[str] = []

class Module(BaseModel):
    id: str
    name: str
    code: str
    professor_id: str
    sessions_per_week: int
    duration_hours: float
    type: str  # 'lecture', 'lab', 'tutorial'
    class_ids: List[str]

class StudentClass(BaseModel):
    id: str
    name: str
    student_count: int
    module_ids: List[str]
    year: str
    program: str

class ScheduleRequest(BaseModel):
    professors: List[Professor]
    modules: List[Module]
    classes: List[StudentClass]
