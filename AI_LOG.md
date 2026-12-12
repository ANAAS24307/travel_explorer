# AI_LOG

## Entry 1: Project setup, Country model and CountryService
**Asked:** Plan the Travel Explorer project and write the Country model and the REST Countries v5 service.
**Produced:** A build order, the `Country.fromJson` model, and `CountryService` with pagination and error handling.
**Wrong or not adapted, and what I changed:**
- The commands used bash syntax (`mkdir` with several paths, `&&`) and failed in PowerShell. I ran each command separately and used `mkdir a, b, c`.
- It assumed the Windows desktop target would work, but Visual Studio is not installed. I switched to Android.
- The default `test/widget_test.dart` broke once I replaced `main.dart`, so I deleted it.
- My files were empty because I never saved the pasted code. I wrote them from PowerShell and checked their size with `dir`.
- The emulator image API 37 failed to install, so I will use an older image.
