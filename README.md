# TVIndex

SwiftUI application for tracking watch progress on local TV show files.

![TVIndex Main View](https://amyy.me/static/files/TVIndex/tvindex-demo.png)

## Settings

Be sure to use "TVIndex -> Preferred Media Application..." to select your
preferred media application. If this is not set, or becomes invalid, it will
default to the default handler for the media file.

## Structure

Seasons are tracked by containing data in the `.tvi` package directory. If
creating a new package, season directories should exist alongside the Info.plist
and cover image.

```
Sample TV Show.tvi
├── cover.png
├── Info.plist
├── Season 01
│   ├── Episode 1.mp4
│   ├── Episode 2.mp4
│   └── Episode 3.mp4
└── Season 02
    └── Episode 1.mp4
```

On filesystems without versioning, this **not** be done. exFAT and other
filesystems don't handle versioning appropriately and should not have media
files bundled in them. In cases like this, store them in a separate location
with the same mapping, choose "Edit -> Custom Media Path...", and select a
directory with the same sort of season structure.

Special formatting occurs if a package is named `Show Name (1999)`.
