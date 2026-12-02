# IDE end-to-end checks

Run controlled-transport AI and editor checks against the installed packages:

```powershell
tests/e2e/Test-E2E.ps1 -Installed -AIOnly
```

This mode exercises reviewed OTA writes, Undo/Redo, independent section choices,
method navigation, numeric and string overload resolution, lexical shadowing,
waiting for a delayed native acknowledgement, source-conflict rejection and IDE
shutdown. It uses copied projects and isolated IDE settings.

For real requests with an existing connection profile and **no application of
proposals**, use the separate review-only mode:

```powershell
tests/e2e/Test-E2E.ps1 -Installed -LiveAIReview -LiveAIProfile 'Your profile'
```

This sends Describe and Review requests for the sample function, then reviews two
methods through the queue. It records the offered parameters, Returns, Remarks
and correction explanations. Optional sections are recorded as absent when the
provider omits them. It never clicks Apply and verifies that both source buffers
and files remain unchanged before closing each IDE. These requests consume the
configured provider's quota. Response and request evidence stays outside Git;
Authorization headers and stored credentials are not captured.

The PasDoc installed-package scenario uses the bundled synthetic Pascal unit and its
same-name text sidecar. Pass `-Installed -PasDocSourceDirectory 'tests/e2e/DocumentationWorkbench/Units'
-LargeProject 'tests/e2e/DocumentationWorkbench/XmlDocE2E.dproj'`. It checks
TPasDocSample and ConvertValue descriptions, sidecar parameter mapping, relative
`@include`/`@includeCode`, acknowledged OTA application and exact Undo before
closing each IDE. Original Pascal and text files are never written.

The older `-RealAI` mode has a different purpose: it tests reviewed application
and Undo on a large source method. Do not use that mode for review-only checks.

Documentation screenshots use neutral English fixtures from
`tests/fixtures/DocumentationShowcase`. Set `XMLDOC_E2E_SHOWCASE=1` and
`XMLDOC_E2E_SCREENSHOTS` to an output directory, then run the installed RAD 12
`-AIOnly` scenario. This renders Inspector, Explorer and an AI proposal at a
larger viewport and browser zoom, using a deterministic local transport without
network requests. Clear these environment variables before running other scenarios.
For native Help Insight illustrations, use `Test-HelpInsight.ps1 -Illustration`
with `DocumentationHints.dpr` and `-InitialSymbol TTextFormatter.NormalizeText`
in each theme. Save the actual popup screenshot and close the probe through its
`close` command so shared templates and settings are restored.

For an installed editor check through Autopilot, run
`Test-E2E.ps1 -Installed -EditorRegression`. Only the disposable probe is
compiled with `AUTOPILOT`; installed plugin packages are left untouched.
When its log says `READY Autopilot editor regression`, attach to that test IDE,
list its registered commands and call `RunEditorRegression` once. Repeat for
each target as the runner advances. The scenario checks includes, Unicode,
paragraphs, XML/Design switching with a pending draft, formatting in Remarks,
acknowledged OTA writes and native Undo/Redo, then closes the IDE normally.
