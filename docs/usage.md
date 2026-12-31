# Usage

## Settings

Edit these at the top of `requiredToolboxes.m`:

| Setting | Meaning |
| --- | --- |
| `folderPath` | Folder to scan, with its sub-folders. By default, the current folder (`pwd`). A relative path also works. |
| `ignoreFiles` | Names of files to skip |
| `ignoreFolders` | Folders to skip, with everything inside them |
| `outputFile` | Report file. By default, `requirements.txt` in `folderPath`. |

You must set them **in the script**. It starts with `clear`, so a `folderPath` set in the workspace beforehand is discarded.

## Ignore lists

`ignoreFiles` takes exact file names. The case must match on every platform, and a name is skipped in every folder.

```matlab
ignoreFiles = {
    'requiredToolboxes.m'
    'legacyPrototype.m'
};
```

`ignoreFolders` takes names or paths:

```matlab
ignoreFolders = {
    '.git'                  % name: skipped at any depth
    'tests'                 % name: skips tests, src/tests, ...
    'external/legacy'       % path relative to folderPath: skips only that folder
    'D:/project/sandbox'    % full path: skips only that folder
};
```

- An entry with `/` or `\` is a path. Any other entry is a folder name.
- Only whole names match: `test` does not skip `tests`.
- Case is ignored on Windows, but not on macOS or Linux.
- Wildcards are not supported.
- Use `{}` to skip nothing.

Ignored folders are not added to the MATLAB path for the analysis. If your code needs a toolbox only through a function in an ignored folder, that toolbox is not reported unless the folder is already on the path.

## Run from a terminal or in CI

From the project folder:

```shell
matlab -batch "addpath('D:/path/to/MATLAB-Get-Required-Toolboxes-Dependencies'); requiredToolboxes"
```

If the script is in the project folder itself, `matlab -batch "requiredToolboxes"` is enough.

The exit code is 1 if the folder does not exist or the report cannot be written. It is 0 if single files could not be analyzed, or if no files were found, so check the report as well.

To fail a build when an unwanted toolbox appears (PowerShell):

```powershell
if (Select-String -Path requirements.txt -SimpleMatch "Signal Processing Toolbox" -Quiet) {
    Write-Error "Disallowed dependency: Signal Processing Toolbox"
    exit 1
}
```

## Read the report

The report has four sections. This is an excerpt from a small sample project scanned with R2025b; `...` marks omitted lines.

```text
Overall/global required MATLAB products/toolboxes:
   1) Image Processing Toolbox
      Version : 25.2
   2) MATLAB
      Version : 25.2
   ...

  Warning: 1 file(s) could not be analyzed, so this list may be
  incomplete. See the per-file list for the reasons.

Toolbox usage summary:
  - Image Processing Toolbox : used in 2 file(s)
        • runAll.m
        • segmentCells.m
  ...

Per-file required MATLAB products/toolboxes:

  broken.m
    (Analysis failed: MATLAB code 'broken.m' contains the following syntax error(s): Line 1 column 20 : A '(' might be missing a closing ')', causing invalid syntax at end of line.)
  ...

  runAll.m
     1) MATLAB
        Version : 25.2
     2) Image Processing Toolbox
        Version : 25.2
  ...

Files analyzed:
  - addOne.m
  ...
```

`Version` is the version installed on your computer, not the oldest one your code works with.

The warning appears only if a file could not be analyzed, for example because of a syntax error. The per-file section gives the reason. A file that needs no toolbox lists only `MATLAB`.

## Problems and solutions

| Problem | Cause | Solution |
| --- | --- | --- |
| `Folder not found` | `folderPath` does not exist | Correct `folderPath` |
| `Could not open requirements.txt for writing.` | You cannot write to the folder or the file | Close the file in other programs, or check permissions |
| `No .m files found after applying ignore lists.` in the report | The folder has no `.m` files, or all are ignored | Check `folderPath` and the ignore lists |
| A toolbox is missing | It is needed only through code in an ignored folder or outside the project | Stop ignoring the folder, or add it to the MATLAB path first |
| A toolbox is missing | The function is called by name, as in `feval('butter', ...)` | Note it by hand; see [Limitations](methodology.md#limitations) |
| A file shows `(Analysis failed: ...)` | MATLAB could not analyze it | Fix the error shown, then run the script again |
