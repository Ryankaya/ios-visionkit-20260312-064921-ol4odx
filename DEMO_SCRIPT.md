# SitePilot QR Demo Script

## Demo goal
Show a realistic job-site flow: **scan QR -> load context -> run operational action -> log result**.

## 60-second demo flow

1. Launch app and show dashboard metrics + action cards.
2. Scan this QR payload:
   `SITE:NYC-014|ZONE:A3|TASK:Panel Inspection|PRIORITY:HIGH|SAFETY:Harness required`
3. Point out auto-populated context:
   - Site: NYC-014
   - Zone: A3
   - Task: Panel Inspection
   - Priority: High
4. Tap **Check In Crew**.
5. Tap **Start Safety Audit**.
6. Tap **Close Task**.
7. Show updated metrics and activity feed entries.

## Alternate payload examples

- URL format:
  `https://ops.example.com/site?site=BOS-220&zone=Roof&task=HVAC+Filter+Swap&priority=urgent&safety=Fall+protection+required`
- JSON format:
  `{"site":"MIA-110","zone":"B2","task":"Pump calibration","priority":"medium","safety":"Lockout-tagout required"}`

## Talking points (product value)

- Reduces manual entry at site level.
- Enforces consistent action steps after every scan.
- Gives supervisors immediate visibility via logs and productivity metrics.
- Easy to integrate with future APIs (tickets, attendance, safety systems).
