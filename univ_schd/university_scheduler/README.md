# University Timetable Scheduler

A full-stack application for automated university timetable generation using Flutter and Python.

## Architecture
- **Frontend**: Flutter (Mobile/Web/Desktop)
- **Backend**: Python FastAPI
- **Algorithm**: Google OR-Tools (Constraint Programming)

## Prerequisites
- Flutter SDK (3.0+)
- Python (3.8+)
- Pip

## Setup Instructions

### 1. Backend Setup (Python)

```bash
cd backend
# Create virtual environment (optional but recommended)
python -m venv venv
# Windows: venv\Scripts\activate
# Mac/Linux: source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run the server
python main.py
# Server will start at http://localhost:8000
```

### 2. Frontend Setup (Flutter)

```bash
# Get dependencies
flutter pub get

# Run the app
# Android/iOS/Desktop:
flutter run

# Web:
flutter run -d chrome
```

## Usage Guide
1. **Professors**: Add professors with their availability references.
2. **Modules**: Create modules (courses) and assign them to professors.
3. **Classes**: Create student groups/classes and enroll them in modules.
4. **Generate**: Go to the "Generate Schedule" tab and click the button.
5. **View**: Explore the generated timetable in the "Timetable" tab.

## Troubleshooting
- **Connection Error**: If running on Android Emulator, ensure `baseUrl` in `lib/utils/constants.dart` is `http://10.0.2.2:8000`. For physical devices, use your computer's local IP.
- **Solver Error**: If scheduling fails, try reducing constraints (e.g., add more available hours or reduce sessions per week).
