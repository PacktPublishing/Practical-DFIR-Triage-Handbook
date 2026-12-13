# If your Windows is not in English

`auditpol` takes subcategory **names**, and those names are translated on Windows installed in another language. On Greek Windows, for example, `/subcategory:"Process Creation"` fails.

There are two ways around it:

1. **Use the English evaluation ISO.** The Microsoft Evaluation Center offers English (United States) and English (United Kingdom). The lab doesn't need any other language, and the book's commands then work as written.
2. **Use the subcategory GUIDs,** which are the same in every language. They come from Microsoft's MS-GPAC specification, "Subcategory and SubcategoryGUID" (checked 2026-11-08):
   https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-gpac/77878370-0712-47cd-997d-b07053429f6d

| Subcategory | GUID |
|---|---|
| Process Creation (4688) | `{0CCE922B-69AE-11D9-BED3-505054503030}` |
| Other Object Access Events (4698) | `{0CCE9227-69AE-11D9-BED3-505054503030}` |
| Security System Extension (4697, not used in the lab) | `{0CCE9211-69AE-11D9-BED3-505054503030}` |

In PowerShell, keep the quotes around the GUID. Without them, PowerShell reads the braces as a script block:

```powershell
auditpol /set /subcategory:"{0CCE922B-69AE-11D9-BED3-505054503030}" /success:enable
auditpol /set /subcategory:"{0CCE9227-69AE-11D9-BED3-505054503030}" /success:enable
```

Status: not yet tested in the author's lab.
