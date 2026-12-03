# Native Studio model updater (Windows)

Download and inspect Update-WetVisualSuite-Studio.ps1 from this branch. From PowerShell in the folder containing the downloaded script, run:

```powershell
.\Update-WetVisualSuite-Studio.ps1
```

The updater downloads the current standalone Alpha.1 model and manifest from the development branch, verifies the exact Git blob hash, then saves the model under Downloads/WetVisualSuite. Existing model files are backed up before replacement. It never executes downloaded Lua, changes Roblox settings, modifies an open Studio place, or changes GitHub branches. The current model filename is fixed; a new release filename requires an explicit updater revision. This is file download automation, not an automatic in-place Studio source replacement. Git blob verification detects inconsistent downloads, not a compromised repository. Review source before use.

In Studio Edit mode in an owned test place, remove the old standalone LocalScript from StarterPlayerScripts (keep only one), import the downloaded RBXMX and move it into StarterPlayerScripts, enable it and press F5. Follow ALPHA_TESTING.md. GitHub raw download requires the repository to be accessible; if private, download the model using your authenticated browser instead. If PowerShell policy blocks scripts, do not disable the policy; use the manual download method. No PowerShell or Roblox runtime test has been performed here.
