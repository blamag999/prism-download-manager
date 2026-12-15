# Prism Lite feature matrix

Status: approved target, implementation pending. **KEEP** means the behavior must survive; **EXCLUDE** means not linked into production Lite if technically separable; **OPTIONAL** means runtime toggle.

| Feature | Full upstream | Lite target | Acceptance |
| --- | --- | --- | --- |
| HTTP/HTTPS, FTP/FTPS | KEEP | KEEP | Normal and interrupted downloads PASS |
| Segmented engine, retry, pause/resume | KEEP | KEEP | Cross-restart checkpoint PASS |
| Refresh URL, checksum, bandwidth limits | KEEP | KEEP | Relevant integration tests PASS |
| Browser extension and native messaging | KEEP | KEEP | Chrome/Edge capture and fail-open PASS |
| Video, HLS/DASH, yt-dlp, FFmpeg | KEEP | KEEP | Download/quality selection PASS |
| Categories, batch, queues, schedules | KEEP | KEEP | Persistence and controls PASS |
| Antivirus post-download integration | KEEP | KEEP | No regression |
| Torrent/magnet and librqbit | KEEP | EXCLUDE | No linked engine, routes, associations or handlers |
| Hugging Face models | KEEP | EXCLUDE | No active model feature or dependency where separable |
| MCP/AI agent server | KEEP | EXCLUDE | No listener / commands |
| Site grabber | KEEP | EXCLUDE | No crawler, UI or background task |
| Media conversion/compression/ZIP extras | KEEP | EXCLUDE | Do not impact video remux |
| Liquid Glass effects | KEEP | REDUCE | Usability preserved |
| Mini window | KEEP | OPTIONAL | Off by default if desired |
| Drop zone | KEEP | OPTIONAL | Off by default |
| Vietnamese / English | KEEP | KEEP | No untranslated critical actions |

Do not silently replace a feature with a no-op. Unsupported API/commands must respond predictably, and disabled controls must not surface.
