<img src="branding/dtr-lockup-light.png" alt="Dental Trait Recorder" width="420">

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25219451.svg)](https://doi.org/10.5281/zenodo.25219451)

Dental Trait Recorder is a free app for scoring dental morphology with ASUDAS, the Arizona State University Dental Anthropology System. You choose a tooth, tap the drawing that matches each trait, and get an Excel file that is ready to analyse. It is meant for people who study teeth in collections, in the field or in class, and it does not assume you know the codes by heart.

![Recording an upper right first molar](docs/images/entry.png)

## What it does

- Covers 47 traits of the permanent crown, the roots and the jaws. Every grade has a schematic drawing and a short description, based on Turner et al. (1991) and Scott and Irish (2017).
- Records individuals and isolated teeth. A loose tooth can be moved into an individual later, and back.
- Keeps "not observable", grade 0 and "not scored" apart, from the form to the Excel file.
- Lets you add your own labels, such as site, period or wear.
- Counts each individual once, with the higher grade of the two sides.
- Leaves the breakpoint to you. In the Excel file you can switch between Irish et al. (2020) and your own, and the frequencies follow. The grades you recorded do not change.
- Lets a team work on the same project, through a server that belongs to the team.

![Drawings and descriptions of the hypocone](docs/images/trait-info.png)

## Download

Get the latest version from [Releases](../../releases).

| File | For |
|---|---|
| `DentalTraitRecorder-1.0.0-windows.zip` | Windows 10 or 11, 64-bit. Unzip the whole folder and run `dental_trait_recorder.exe`. |
| `DentalTraitRecorder-1.0.0-android.apk` | Android 7 or later, 64-bit phones. For team projects only. |

Windows and Android will warn you that they do not know the app, because it is not signed with a paid certificate or sold in a store. The guide explains what to press.

## Start here

Open the app, press **New project**, then **New entry**. The **?** button on each screen explains that screen.

The [user guide](docs/user-guide.md) covers everything, with pictures. The same guide comes with the app as a PDF.

## Working as a team

Each team uses its own free [Supabase](https://supabase.com) project, so the data stays with the team. One person sets it up in about fifteen minutes, following [chapter 6 of the guide](docs/user-guide.md#6-working-as-a-team). The others paste a code.

## What has been tested

Recording, Excel and backups have been used on Windows, and the workbook has been checked in Microsoft Excel. Signing in, creating a team project and sending teeth to the server have been tried on Windows with a real Supabase server. A computer and an Android phone have worked on the same project through a real Supabase server: teeth saved on either one reached the other, and a tooth changed on both was offered as a conflict and settled. Viewer access, saving on the phone without a connection and Excel export from the phone have been tested only with a simulated server. If you try them, please tell me how it went under [Issues](../../issues).

## How to cite

> Dyowe Roig, A. E. (2026). Dental Trait Recorder (version 1.0.0) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.25219451

This DOI always leads to the newest version. Version 1.0.0 on its own is https://doi.org/10.5281/zenodo.25219452.

GitHub's "Cite this repository" button gives it in other formats. Please cite as well the breakpoints and the scoring system you used:

- Irish, J. D., Morez, A., Girdland Flink, L., Phillips, E. L. W., & Scott, G. R. (2020). Do dental nonmetric traits actually work as proxies for neutral genomic data? *American Journal of Physical Anthropology*, 172(3), 347–375.
- Scott, G. R., & Irish, J. D. (2017). *Human Tooth Crown and Root Morphology*. Cambridge University Press.
- Turner, C. G., II, Nichol, C. R., & Scott, G. R. (1991). Scoring procedures for key morphological traits of the permanent dentition. In *Advances in Dental Anthropology* (pp. 13–31). Wiley-Liss.

## Building it yourself

You need [Flutter](https://flutter.dev), the Visual Studio Build Tools with the C++ workload for Windows, and the Android SDK for Android.

```
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter build windows
flutter build apk --release --target-platform android-arm64
```

The server's tables are in `supabase/migrations`. After changing them, run `python supabase/build_setup.py`. After changing the guide, run `dart run tool/build_guide.dart` in `app`.

## Licence

The code and the drawings are under the [MIT licence](LICENSE), © 2026 Albert Epitíe Dyowe Roig.

The Excel export uses Syncfusion Flutter XlsIO, which has [its own licence](https://www.syncfusion.com/products/communitylicense). You do not need one to use the app. If you build or change it, you need a Syncfusion licence; their Community License is free for those who qualify.
