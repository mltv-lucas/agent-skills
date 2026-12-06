---
name: travel-planner
description: >-
  Plans multi-day travel itineraries from a shared Google Maps list URL and flight
  numbers, then exports a cleanly formatted itinerary to Google Sheets in the user's
  Google Drive. Use this skill whenever the user asks to plan a trip, organize pinned
  Google Maps places into a daily itinerary, or save a travel plan to Google Sheets /
  Google Drive.
---

# Travel Planner Skill

Follow this workflow whenever planning a trip from Google Maps pins and saving it to Google Sheets.
All relative paths below (`config.local.yaml`, `config.example.yaml`, `scripts/fetch_gmaps_list.py`) refer to files inside **this skill's directory** (the folder containing this `SKILL.md`).

## Step 0: First-Run Initialization (Local Config)
Before accessing Google Drive / Sheets or sharing files:
1. Check if `config.local.yaml` exists in this skill's directory.
2. **If `config.local.yaml` does NOT exist**:
   - Read `config.example.yaml` in this skill's directory to see the expected schema.
   - Ask the user for their personal defaults (at minimum their `user_google_email`; optionally their preferred Google Drive travel folder(s), default language, and frequent travel companions for sharing).
   - Write their answers to `config.local.yaml` in this skill's directory (this file is gitignored and stays strictly local to this machine).
3. **If `config.local.yaml` exists**:
   - Read it silently and use its values (`user_google_email`, `travel_folders`, `companions`, `default_language`) throughout the workflow.

## Step 1: Extract Google Maps Pinned Places
If the user provides a shared Google Maps list URL (e.g., `https://maps.app.goo.gl/...`):
1. Run the helper script located in this skill's directory (requires network access):
   ```bash
   python3 "<SKILL_DIR>/scripts/fetch_gmaps_list.py" "<URL>"
   ```
2. Review the extracted JSON (`list_title`, `places` with `name`, `address`, `lat`, `lng`, `note`, `maps_url`).
3. Classify each place (Hotel/Accommodation, Restaurant/Food, Cafe, Attraction, Shop, Spa/Activity).
4. For any unfamiliar places or key restaurants/spas, use web search to verify:
   - What the place actually is (do not guess from the name alone).
   - Opening hours, last order times, and weekly closed days.
   - Reservation requirements (especially on holidays/weekends) and booking contact (phone / website / social page).

## Step 2: Check Flight Schedules & Dates
If the user provides flight numbers (e.g., `CX743`, `CX740`):
1. Use web search to check typical departure/arrival times, terminals, and time zone differences.
2. Estimate realistic arrival-to-hotel time (immigration + baggage + airport transfer) for Day 1, and airport departure buffer (~2.5–3 hours before international flights) for the return day.
3. Check the exact days of the week for the trip dates to account for weekend-only events (e.g., night markets, walking streets) or weekday closures.

## Step 3: Build a Geographically Clustered Itinerary
1. Use the hotel (if pinned) as the anchor base.
2. Group nearby places together by neighborhood/coordinates to minimize backtracking.
3. Respect opening hours, meal times, and realistic pacing.
4. Clearly distinguish between **pinned places from the user's Google Maps list** and **optional nearby fillers / suggestions** added to connect the route.
5. Highlight practical tips: places needing reservations, holiday/weekend crowds, local transport, and seasonal weather.
6. Reply in the user's language (match the user's message or `default_language` in `config.local.yaml`).

## Step 4: Inspect Google Drive Filing & Confirm Save Location
Before creating or updating a Google Sheet (via the `google-workspace` MCP server):
1. Use `user_google_email` from `config.local.yaml` (unless the user specifies another account).
2. **If the user has NOT explicitly specified a target Google Sheet file or Drive folder path**:
   - Inspect `folder_id: "root"` and any folders configured under `travel_folders` in `config.local.yaml` (using `list_drive_items` / `search_drive_files`) to see existing folder structure and naming conventions.
   - **Ask the user to confirm** which folder to place the new Google Sheet in (or whether to update an existing Sheet) before creating the file.

## Step 5: Create & Format the Google Sheet
Once the user confirms the destination folder / file:
1. Create the spreadsheet directly in the confirmed `folder_id` using `create_spreadsheet` with two tabs:
   - **`行程總覽`** (Daily Itinerary)
   - **`清單與訂位`** (Pinned Places & Booking Checklist)
2. Structure **`行程總覽`**:
   - Row 1: Merged title banner (trip title & dates).
   - Row 2: Flight & hotel summary bar.
   - Row 4 (Header): `日期 / 天數` | `時間` | `地區` | `地點名稱` | `地址` | `預計交通方式` | `營業時間 / 備註（訂位・貼士）` | `Google Maps`
   - Group rows under merged Day section headers (`Day 1`, `Day 2`, ...), and include clickable Google Maps links where available.
   - Highlight rows that require advance booking (e.g., restaurants, spas) with a soft warm background (`#FFF8E7`).
3. Structure **`清單與訂位`**:
   - List all pinned places from the user's Google Maps list with columns: `#` | `分類` | `地點名稱` | `安排日子` | `地區` | `地址` | `營業時間` | `需否訂位 / 聯絡方式` | `Google Maps` | `備註`.
4. Format cleanly with `format_sheet_range` and `resize_sheet_dimensions`:
   - Freeze top header rows, bold & shade headers, apply light borders, enable `WRAP` text wrapping, and set readable column widths.
   - **Important**: In `resize_sheet_dimensions`, use `auto_resize_rows` (list of 1-based integers) rather than `row_sizes` (string keys can trigger type validation errors).
5. Provide the direct clickable link to the created Google Sheet.

## Step 6: Share with Travel Companions (If Requested)
If the user asks to share the itinerary:
1. Look up the companion's email in `companions` inside `config.local.yaml` (or check permissions on existing shared travel files if not listed).
2. Call `manage_drive_access` with `action: "grant"`, `share_type: "user"`, `role` from config (default `writer`), and `send_notification: true`.
3. Confirm the shared email address and permission level in the reply.
