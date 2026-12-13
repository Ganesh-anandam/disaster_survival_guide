# Before public release

This app is not a substitute for emergency services or official warnings.

- [ ] Audit every first-aid instruction against current recognised clinical first-aid guidance; have a qualified reviewer approve medical copy.
- [ ] Verify local emergency numbers using authoritative country-specific sources and ensure the user chooses the applicable region.
- [ ] Make it explicit that opening a dialer or SMS composer does not mean an emergency call was connected or a message delivered.
- [ ] Treat public map results as **unverified facilities**, not certified shelters or navigable safe routes.
- [ ] Never infer a safe evacuation path solely from a compass bearing or straight-line distance.
- [ ] Check whether the device still has stored content after airplane mode, reboot, and app update.
- [ ] Check GPS accuracy, fix time, permission denials and fallback copy.
- [ ] Perform accessibility audits with TalkBack and large text.
- [ ] Test Android 11+ Wi-Fi debugging on real devices and verify Android permission prompts.
- [ ] Set up trusted official data feeds before adding live alerts; include a timestamp and stale-data indicator.
- [ ] Do not advertise browser/PWA offline support until the web platform, persistent storage and service worker are implemented and tested.
- [ ] Confirm privacy policy, retention and backup controls for locally saved contact details.

## Implementation boundary

Current development focuses on Flutter Android and responsive Flutter layouts. The repository has no Flutter web target, and SQLite support in the current database helper is not a valid persistent Flutter web implementation. Chrome browser testing is not yet possible with this tree. A separate planned web migration is needed.
