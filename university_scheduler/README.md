# University Scheduler — Timetable Management System

> 🇫🇷 [Version française ci-dessous](#-version-française)

## 🇬🇧 English

### Overview

University Scheduler is a timetable scheduling application with a Flutter frontend and Python backend. It handles course scheduling, room allocation, professor assignments, and generates conflict-free timetables with PDF export capabilities.

### Features

- **Timetable Generation**: Automated conflict-free schedule creation
- **Course Management**: Add courses, professors, and rooms
- **Room Allocation**: Smart room assignment based on capacity
- **PDF Export**: Generate printable timetable PDFs
- **Color Coding**: Visual course differentiation (flutter_colorpicker)
- **Form Validation**: Robust input validation (flutter_form_builder)
- **Backend API**: Python backend for scheduling algorithms

### Tech Stack

| Component | Technology |
|-----------|-----------|
| Frontend | Flutter (Dart) |
| Backend | Python |
| State Management | Provider |
| Forms | flutter_form_builder |
| PDF Export | pdf + printing |
| API | HTTP package |
| Data Models | json_serializable + equatable |

### Getting Started

```bash
# Frontend
cd university_scheduler
flutter pub get
flutter run

# Backend
cd backend
pip install -r requirements.txt
python main.py
```

---

## 🇫🇷 Version Française

### Aperçu

University Scheduler est une application de planification d'emplois du temps avec un frontend Flutter et un backend Python. Elle gère la planification des cours, l'allocation des salles, l'affectation des professeurs et génère des emplois du temps sans conflits avec export PDF.

### Fonctionnalités

- **Génération d'Emploi du Temps** : Création automatique de plannings sans conflits
- **Gestion des Cours** : Ajouter des cours, professeurs et salles
- **Allocation des Salles** : Attribution intelligente basée sur la capacité
- **Export PDF** : Générer des emplois du temps imprimables en PDF
- **Code Couleur** : Différenciation visuelle des cours (flutter_colorpicker)
- **Validation de Formulaires** : Validation robuste des entrées (flutter_form_builder)
- **API Backend** : Backend Python pour les algorithmes de planification

### Stack Technique

| Composant | Technologie |
|-----------|------------|
| Frontend | Flutter (Dart) |
| Backend | Python |
| Gestion d'état | Provider |
| Formulaires | flutter_form_builder |
| Export PDF | pdf + printing |
| API | package HTTP |
| Modèles de données | json_serializable + equatable |

### Démarrage Rapide

```bash
# Frontend
cd university_scheduler
flutter pub get
flutter run

# Backend
cd backend
pip install -r requirements.txt
python main.py
```

---

## License

MIT
