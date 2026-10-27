# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 8. WID — Widgets

> **As any user, I want my countdown visible without opening the app — because that is the whole point.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-WID-01 | One home screen widget in one style is available on the **Free** tier | M | Free | 1.0 | §6.1 BA |
| FR-WID-02 | All widget surfaces, styles and multi-event layouts are Premium | M | Premium | 1.0 | §6.1 BA |
| FR-WID-03 | iOS: Home Screen widget, small/medium/large | M | Both | 1.0 | §9.3 |
| FR-WID-04 | iOS: Lock Screen widgets — rectangular, circular, inline | M | Premium | 1.0 | §9.3 |
| FR-WID-05 | iOS: StandBy support | M | Premium | 1.0 | §9.3 |
| FR-WID-06 | Android: home screen widget, multiple sizes | M | Both | 1.0 | §9.4 |
| FR-WID-07 | Widgets render correct values after a cold boot with the app never launched | M | Both | 1.0 | §2.2, §9.2 |
| FR-WID-08 | Widgets update at local midnight without the app running | M | Both | 1.0 | §7.5 |
| FR-WID-09 | iOS widgets support second-resolution live countdown | S | Premium | 1.0 | §9.3 |
| FR-WID-10 | Android widgets display **minute resolution at finest** | M | Both | 1.0 | §9.4 |
| FR-WID-11 | The user selects which event(s) a widget displays | M | Both | 1.0 | §9.2 |
| FR-WID-12 | Shared events appear on widgets, visually flagged as shared | S | Premium | 1.0 | §9.7 |
| FR-WID-13 | Wear OS tile showing the next event at day resolution | S | Premium | 1.0 | §9.6 |
| FR-WID-14 | Wear OS complications | W | Premium | — | §9.6 |
| FR-WID-15 | Apple Watch app | W | Premium | — | §5.4 BA |

### Acceptance criteria

**AC-WID-07 — cold boot correctness**

The defining widget requirement. A widget that needs the app to have run is not a widget.

```gherkin
Given a widget placed on the home screen
  And the device has been rebooted
  And the Sooner app has not been launched since reboot
 When the user views the home screen
 Then the widget shows the correct remaining count for the selected event
```

**AC-WID-08 — unattended midnight update**
```gherkin
Given a widget showing "5 days left"
  And the app is not running
 When the device local clock passes midnight
 Then within 5 minutes the widget shows "4 days left"
```

**AC-WID-10 — no per-second Android updates**
```gherkin
Given an Android home screen widget
 When any display format is selected
 Then the finest resolution offered is minutes
  And the widget is not updated more than once per minute
```

*Rationale: per-second widget updates on Android drain battery and trigger OEM power-manager termination, which costs more in reliability than the feature returns. This is a deliberate platform asymmetry, not an omission.*
