# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
### Features
- Added an option to synchronize in-house app (.ipa) and eBook (.epub, .pdf, .ibooks) files between Cloud DPs (JCDS2) and local folders, using the "Include in-house apps and eBooks" setting or the `--includeAppsAndEbooks` (`-ia`) command line argument. It's off by default. Package records aren't created for these files, and they are never deleted from the destination after synchronization.

## [1.5.3] - 2026-4-17
### Bug fixes
- Fixed a crash that could happen during file uploads.

## [1.5.2] - 2025-9-5
### Bug fixes
- Added an API call that tells Jamf Pro to update the inventory after uploading to a Cloud DP (GitHub issue #16 "Packages uploaded through Jamf Sync sometimes do not install from a policy", #41 "Packages failing on install when syncing with 1.3.3+", #63 "The packages uploaded to S3 cloud DP via Jamf Sync couldn't be downloaded", #66 "Where does JamfSync store calculated Checksums for destination?").
- Updated the recommended privileges to reference "Jamf Cloud Distribution Service Files" instead of "Jamf Content Distribution Service Files"(GitHub issue #72 "API Endpoint terminology changes"). 
- Fixed an issue caused by a Jamf Pro change where checking to see if a distribution point had the ability to upload to a cloud instance would error out (GitHub issue #73 "Error connecting to JAMF Pro 11.20.0").

### Enhancements
- Updated some API calls from the deprecated version to the non-deprecated version.

## [1.5.1] - 2025-2-10
### Bug fixes
- No longer delete keychain credentials when mounting a file share fails.

## [1.5.0] - 2025-1-29
### Features
- Added the option in settings to restrict deletions after synchronization and manual deletions either entirely or to allow only deleting files or allowing deletion of both files and packages. (Issue #42)
- Changed the prompt for password for a file share to also include the username so it's possible to change it from what Jamf Pro uses. It will save the last username that was used successfully. (Potential fix for issue #48 and #49)
- Added a --dryRun command line flag so you can see what will be copied and deleted without actually doing anything, and also added a dry run checkbox to the main view. (Issue #51)
- Added a view where Jamf Pro servers can be activated or deactivated, and added a setting to have it display at startup before it reads any data from the servers. By limiting the number of active servers, startup time can be greatly reduced. (Issue #55)
- Made it so you can upload zip files when clicking the + button for a distribution point. (Issue #59)
### Bug fixes
- Made it unmount file shares after command line processing is completed. (Issue #50)

## [1.4.0] - 2024-10-25
### Features
- Added a settings view and a setting for allowing deletions after synchronization. This defaults to off so it's less likely for someone to delete files unintentionally.
### Enhancements
- Added some more detail to the synchronization confirmation message about how much will be deleted if one of the deletion options is chosen and added a warning that deletion cannot be undone.
- Prevent macOS prompt for credentials from appearing if authentication fails on a file share and removes the keychain entry with the wrong credentials.
### Bug fixes
- Prevent the machine running Jamf Sync from going to sleep when copying files to an AFP/SMB share.
- Fix permission issues when syncing to a file share (GitHub issue #18 "Permissions issue with packages when using Jamf Sync")
- Fixed an issue where it could crash if the Jamf Pro instance didn't have any packages.

## [1.3.3] - 2024-10-21
### Bug fixes
- Added multipart uploads to solve an issue with >5GB uploads to JCDS distribution points. (GitHub issue #4 "Not able to upload huge files like 14GB.")
- Changed the wording for the delete prompt to be a little less ambiguous. (GitHub issue #11: "Delete dialog ambiguity")
- Fixed an issue where Cancel didn't stop uploading to a JCDS distribution point. (GitHub issue #15: "The file upload action cannot be canceled")
- Fixed an issue where it would attempt to synchronize files that are not allowed by Jamf Pro. (GitHub issue #25: "UNSUPPORTED_FILE_TYPE")
- Fixed a problem where it would only load 100 packages from Jamf Pro. This fix likely also fixed a DUPLICATE_FIELD error that would sometimes happen. (GitHub issue #28: "DUPLICATE_FIELD packageName")
- Fixed an issue that would cause a synchronization from JCDS to Cloud to fail.
- Fixed an issue where the progress view wouldn't go away if the synchronization completed while the cancel confirmation was shown.
- Changed the wording when it fails to unmount a file share to indicate that it may have been unmounted externally.

## [1.3.2] - 2024-07-02
### Bug fixes
- Fixed an issue where it would fail to copy a file from a JCDS DP to a file share DP.

## [1.3.1] - 2024-06-25
### Bug fixes
- Fixed an issue where some package fields for packages on the server would be overwritten with default values when packages were updated.
- Made it so you can delete a package on the Jamf Pro server that doesn't have a file associated with it, as long as "Files and associated packages" is selected.
- Fixed an issue where the Synchronize button may not activate after synchronization is completed.
- Made a change so when transferring files from JCDS distribution points to local or file share distribution points, it will retain the Posix and ACL permissions that are used when creating new files in the destination directory.
- Updated the command line argument help and the documentation regarding that.
- Made a change so that if connecting to a Jamf Pro server fails due to invalid credentials, it will prompt for credentials.
- Changed the prompt for the file share password to include the server address so it is more obvious what password to specify.

## [1.3.0] - 2024-05-08
### Features
- Added buttons below the source and destination distribution point to allow local files to be added or removed directly to/from the distribution point.
- Added the ability to copy selected log messages to the clipboard.
- Added support for mpkg files.
### Bug fixes
- Changed the timeout for uploads to an hour to solve an issue with large uploads. This does not solve the issue with files > 5 GB that are uploaded to a JCDS2 DP.
- Fixed an issue with the "Cloud" DP type where the file progress wasn't quite right.

## [1.2.0] - 2024-04-16
### Features
- Added the ability to use the v1/packages endpoint on Jamf Pro version 11.5 and above, which includes the ablity to upload files to any cloud instance that Jamf Pro supports. It shows up as a distribution point called "Cloud", but only for the destination since there isn't a way to download those files at this time.
### Enhancements
- Made the column headers resizable.
- Made it so it will show packages ending with ".pkg.zip" and if a package is non-flat (right click menu has "Show Package Contents"), it will only show up in the list if it doesn't have a corresponding ".pkg.zip" file. When a non-flat package is transferred, it will create a corresponding ".pkg.zip" file in the same directory and just transfer that.
- Updated the About view.
### Bug fixes
- Fixed an issue where files containing a "+" (and possibly other characters) would fail to upload to JCDS2 distribution points.

## [1.1.0] - 2024-03-19
### Features
- Made the package, savable item and the log message list columns sortable by clicking on the column headers.
### Enhancements
- Update AWS signature/header generation to AWS Signature Version 4 format, which improves JCDS 2 support.
- Replaced CommonCrypto with CrytoKit.
### Bug fixes
- Fixed an issue where it could indicate that JCDS2 was available when it was not.
- Fixed an issue where the icons in the source list could be incorrect.

## [1.0.0] - 2024-02-09
- First public release.
- Synchronization between local folders, and file shares and JCDS2 distribution points from Jamf Pro instances.
- Made checksum calculations on-demand instead of automatic.
