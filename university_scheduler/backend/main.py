from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from models.input_models import ScheduleRequest
from models.output_models import ScheduleResponse
from scheduler.constraint_solver import TimetableScheduler
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="University Timetable Scheduler API")

# Enable CORS for Flutter app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins for development
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def read_root():
    return {"message": "University Timetable Scheduler API", "status": "running"}

@app.get("/health")
def health_check():
    return {"status": "healthy"}

@app.post("/generate-schedule", response_model=ScheduleResponse)
async def generate_schedule(request: ScheduleRequest):
    """
    Generate an optimized timetable based on input data
    """
    try:
        logger.info(f"Received scheduling request with {len(request.professors)} professors, "
                   f"{len(request.modules)} modules, {len(request.classes)} classes")
        
        if not request.professors or not request.modules or not request.classes:
             raise HTTPException(status_code=400, detail="Data cannot be empty")

        # Initialize scheduler
        scheduler = TimetableScheduler(
            professors=request.professors,
            modules=request.modules,
            classes=request.classes
        )
        
        # Generate schedule
        result = scheduler.solve()
        
        if result["success"]:
            logger.info("Schedule generated successfully")
            return result
        else:
            logger.error(f"Failed to generate schedule: {result['message']}")
            # We return a 200 OK with success=False to handle it gracefully in frontend
            return {
                "success": False, 
                "message": result["message"], 
                "schedule": [],
                "metrics": None
            }
            
    except Exception as e:
        logger.error(f"Error generating schedule: {str(e)}")
        import traceback
        traceback.print_exc()
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/validate-input")
async def validate_input(request: ScheduleRequest):
    """
    Validate input data without generating schedule
    """
    try:
        errors = []
        
        # Check if professors can teach their assigned modules
        professor_modules = {}
        for p in request.professors:
            for m_id in p.module_ids:
                professor_modules.setdefault(m_id, []).append(p.id)
                
        for module in request.modules:
            if module.professor_id not in [p.id for p in request.professors]:
                 errors.append(f"Module '{module.name}' assigned to unknown professor ID: {module.professor_id}")
            
            # Optionally check if the professor lists this module in their module_ids
            # This depends on which side is the 'source of truth'. 
            # In our UI, we assign module to professor.
            pass
        
        # Check if classes have valid modules
        available_modules = {m.id for m in request.modules}
        for cls in request.classes:
            for module_id in cls.module_ids:
                if module_id not in available_modules:
                    errors.append(f"Class '{cls.name}' has unknown module ID: {module_id}")
        
        if errors:
            return {"valid": False, "errors": errors}
        else:
            return {"valid": True, "message": "Input data is valid"}
            
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/check-conflicts")
async def check_conflicts(request: ScheduleRequest):
    """Check for scheduling conflicts without generating full schedule"""
    # Simple pre-check logic could go here
    # For now, just return valid
    return {
        "has_conflicts": False,
        "conflicts": []
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
