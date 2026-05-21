from pydantic import BaseModel
from typing import List, Optional

class Session(BaseModel):
    module_id: str
    module_name: str
    professor_id: str
    professor_name: str
    class_id: str
    class_name: str
    day: str
    start_time: str
    end_time: str
    room_id: Optional[str] = None

class ScheduleMetrics(BaseModel):
    total_sessions: int
    average_professor_working_days: float
    professors_count: int
    modules_count: int
    classes_count: int

class ScheduleResponse(BaseModel):
    success: bool
    schedule: List[Session] = []
    metrics: Optional[ScheduleMetrics] = None
    message: Optional[str] = None
