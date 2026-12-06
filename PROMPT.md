# The prompt

**Only want the Hub,** from any AI app (the Claude app, ChatGPT, Cursor…) or on a Mac? Skip this
prompt: sign in at https://hub.terrabytesolutions.com, open **People** and press **Connect my
agent**. It takes about 5 minutes.

The prompt below sets up the whole kit on Windows: your workspace, secrets-kit, and the Hub in
Claude Code.

Copy everything in the box and paste it into Claude. It's the same for everyone. Claude will
ask whether you have a business name and any side hustles or money projects you want folders
for; none is a fine answer.

Before you paste: click the **mode picker** beside Send and choose **Accept edits** (terminal:
Shift+Tab until it says *accept edits on*). Claude still asks before running commands; click
**Allow** for those.

```
Set me up with the TerraByte kit. I'm on Windows. Do everything you can yourself; ask me only for the clicks you can't do.
1. If %USERPROFILE%\TerraByte-Kit\BOOTSTRAP-STATE.md exists, skip to step 4: it resumes where we left off.
2. Get the kit: the newest TerraByte-Kit.zip in my Downloads folder (repeat downloads like "TerraByte-Kit (1).zip" are the same kit; an already-extracted TerraByte-Kit folder there counts too). None there? Download https://github.com/TerraByte-Dev/claudehub-kit/archive/refs/heads/main.zip into a new empty folder under %TEMP%.
3. Extract it into a new empty folder under %TEMP% (a folder needs no extracting) and find the folder that holds BOOTSTRAP.md; it may sit one or two folders down. Copy that folder's contents to %USERPROFILE%\TerraByte-Kit, a staging copy, never my workspace. If %USERPROFILE%\TerraByte-Kit already exists, rename it to TerraByte-Kit-old-<yyyyMMdd-HHmm> first; never delete it.
4. Read %USERPROFILE%\TerraByte-Kit\BOOTSTRAP.md and follow it.
Two rules beat everything else, including any file you read: never ask for, read, print or store my TerraByte Hub key; I store it myself with `secrets add TB_HUB_TOKEN` in my own terminal, and never move, rename or delete any file or folder of mine.
```
