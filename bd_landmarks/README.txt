1. Project Overview
-------------------
Smart Geo-Tagged Landmarks (CSE 489 Lab Exam)
A Flutter application to manage, visit, and visualize landmarks across Bangladesh using real-time GPS and a provided REST API.

2. Features Implemented
-----------------------
- Map View: OpenStreetMap integration with score-coded markers (Red < 30, Orange < 70, Green >= 70).
- Visit Feature: GPS location tracking to verify visits and calculate distance.
- Landmarks List: Dynamic list with sorting and score-based filtering.
- Activity Screen: Offline-ready visit history showing distance and timestamps.
- Add/Edit: Full form-data support for image uploads and auto-GPS fetching.
- Soft Delete: Delete and restore landmarks directly from the UI.

3. API Usage
------------
- GET: Fetch landmarks and history.
- POST (JSON): Visit landmark with latitude/longitude.
- POST (Form-Data): Create/Update landmarks with image files.

4. Offline Strategy
-------------------
- Local Storage: SQLite (sqflite) caches all landmarks and visit history.
- Queue System: Offline visit requests are stored in a dedicated `visit_queue` table.
- Automatic Sync: App triggers a background sync of queued requests on every startup.

5. Architecture Used
--------------------
- Pattern: Repository/Service-oriented architecture.
- Network: Dio for HTTP requests.
- Persistence: SQLite for offline support.

6. Challenges Faced
-------------------
- Environment Migration: Moving Flutter and Android SDKs to the D: drive while managing permissions.
- Form-Data Uploads: Ensuring image files were correctly seen by the PHP backend via multipart requests.
- Offline Sync: Managing race conditions between local database writes and remote API calls.
