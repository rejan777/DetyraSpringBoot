# EventHub API - Kontrata dhe Dizajni

Ky dokument përshkruan endpoint-et e EventHub API për menaxhimin e eventeve dhe regjistrimeve.

## 1. Tabela e Endpoint-eve

| Metoda | URL | Çfarë merr (Request) | Çfarë kthen (Response) | Status Code |
| :--- | :--- | :--- | :--- | :--- |
| **GET** | `/api/events` | Asgjë *(opsionale: `?category=tech`)* | Lista e të gjitha eventeve | `200 OK` |
| **GET** | `/api/events/{id}` | `id` e eventit në URL | Detajet e një eventi të caktuar | `200 OK` / `404 Not Found` |
| **POST** | `/api/events` | JSON me të dhënat e eventit | Eventi i krijuar me `id` të re | `201 Created` |
| **PUT** | `/api/events/{id}` | `id` në URL + JSON me të gjitha fushat | Eventi i përditësuar plotësisht | `200 OK` / `404 Not Found` |
| **PATCH** | `/api/events/{id}` | `id` në URL + JSON vetëm me fushën e re | Eventi me ndryshimin e aplikuar | `200 OK` / `404 Not Found` |
| **DELETE** | `/api/events/{id}` | `id` e eventit në URL | Konfirmim fshirjeje | `200 OK` / `204 No Content` |
| **POST** | `/api/events/{eventId}/registrations` | `eventId` + JSON (`fullName`, `email`) | Konfirmimi i regjistrimit | `201 Created` / `400 Bad Request` |
| **GET** | `/api/events/{eventId}/registrations` | `eventId` në URL | Lista e pjesëmarrësve të eventit | `200 OK` / `404 Not Found` |
| **DELETE** | `/api/events/{eventId}/registrations/{regId}` | `eventId` dhe `regId` në URL | Anulimi i regjistrimit | `200 OK` / `204 No Content` |

---

## 2. Shembuj të Request & Response (JSON)

### Krijimi i një eventi (`POST /api/events`)
**Request Body:**
```json
{
  "title": "Java Meetup Tirana",
  "description": "Diskutim mbi Spring Boot dhe REST APIs",
  "date": "2026-12-15T18:00:00",
  "location": "Tiranë",
  "capacity": 50
}
```

**Response (`201 Created`):**
```json
{
  "id": 1,
  "title": "Java Meetup Tirana",
  "description": "Diskutim mbi Spring Boot dhe REST APIs",
  "date": "2026-12-15T18:00:00",
  "location": "Tiranë",
  "capacity": 50
}
```

### Regjistrimi në event (`POST /api/events/1/registrations`)
**Request Body:**
```json
{
  "fullName": "Arben Hoxha",
  "email": "arben.hoxha@example.com"
}
```

**Response (`201 Created`):**
```json
{
  "registrationId": 101,
  "eventId": 1,
  "fullName": "Arben Hoxha",
  "email": "arben.hoxha@example.com",
  "status": "CONFIRMED"
}
```
