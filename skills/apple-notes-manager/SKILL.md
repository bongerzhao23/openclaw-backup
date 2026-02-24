---
name: apple-notes-manager
description: Manage Apple Notes (macOS) with AppleScript. Use when the user needs to create, update, search, or organize notes in Apple Notes app. Supports creating notes in specific folders, formatted Markdown output, and batch operations. Trigger phrases include "create note", "add to notes", "save to Apple Notes", "organize notes", "update note", "search notes", "make a note", "备忘录", "笔记", "记录到备忘录".
---

# Apple Notes Manager

Manage Apple Notes on macOS using AppleScript automation.

## Capabilities

- Create new notes with formatted content
- Create notes inside specific folders
- Search existing notes by title or content
- Update existing notes
- Delete and reorganize notes
- Batch operations for multiple notes

## Prerequisites

- macOS with Apple Notes app
- AppleScript execution permissions
- User must grant accessibility permissions if prompted

## Basic Usage

### Creating a Note

```applescript
tell application "Notes"
    activate
    make new note with properties {name:"Note Title", body:"Note content"}
end tell
```

### Creating a Note in a Folder

```applescript
tell application "Notes"
    activate
    set targetFolder to first folder whose name is "FolderName"
    make new note at targetFolder with properties {name:"Title", body:"Content"}
end tell
```

### Creating a Folder if Not Exists

```applescript
on getOrCreateFolder(folderName)
    tell application "Notes"
        try
            return first folder whose name is folderName
        on error
            return make new folder with properties {name:folderName}
        end try
    end tell
end getOrCreateFolder
```

## Markdown Formatting for Apple Notes

Apple Notes supports these formatting styles:

### Headers
```
# 一级标题
## 二级标题
### 三级标题
```

### Lists
```
- 无序列表项
- 另一个项目

1. 有序列表
2. 第二项
```

### Emphasis
```
**粗体文字**
*斜体文字*
~~删除线~~
```

### Dividers
```
---
```

### Tables (rendered as formatted text)
```
| 列1 | 列2 | 列3 |
|-----|-----|-----|
| A   | B   | C   |
```

## Using the Helper Script

The skill includes a helper script at `scripts/notes_manager.scpt`:

### Create a simple note
```bash
osascript scripts/notes_manager.scpt create "Title" "Body content"
```

### Create note in folder
```bash
osascript scripts/notes_manager.scpt create-in-folder "MyFolder" "Title" "Body"
```

### Search notes
```bash
osascript scripts/notes_manager.scpt search "keyword"
```

### Update existing note
```bash
osascript scripts/notes_manager.scpt update "Title" "New body content"
```

## Common Patterns

### Formatting Content for Notes

Always format content with proper spacing:

```applescript
set noteBody to "# 标题" & return & return & \
    "## 小节" & return & return & \
    "• 列表项1" & return & \
    "• 列表项2" & return & return & \
    "普通段落文字"
```

### Handling Special Characters

Escape quotes and backslashes in content:
- Replace `"` with `\"`
- Replace `\` with `\\`

### Creating Multi-Section Notes

Use double `return` for paragraph breaks:
```applescript
set section1 to "## 第一部分" & return & return & "内容..."
set section2 to "## 第二部分" & return & return & "内容..."
set fullBody to section1 & return & return & "---" & return & return & section2
```

## Error Handling

Always wrap operations in try-catch:

```applescript
try
    -- note operation
on error errMsg
    return "Error: " & errMsg
end try
```

## Best Practices

1. **Activate Notes**: Always `activate` the Notes app to ensure it's running
2. **Check for duplicates**: Search for existing notes with same title before creating
3. **Use folders**: Organize notes into logical folders
4. **Format consistently**: Use Markdown-style formatting for readability
5. **Delete old versions**: When updating, consider deleting old notes with same title

## Example Workflows

### Movie Recommendations List

```applescript
set noteTitle to "电影推荐清单"
set noteBody to "# 🎬 电影推荐" & return & return & \
    "## 科幻类" & return & return & \
    "• **星际穿越** - 2014" & return & \
    "• **盗梦空间** - 2010" & return & return & \
    "---" & return & return & \
    "整理时间：" & (current date as string)

tell application "Notes"
    make new note with properties {name:noteTitle, body:noteBody}
end tell
```

### Recipe Collection

```applescript
set folderName to "食谱"
set noteTitle to "年夜饭菜单"
set noteBody to "# 🧧 年夜饭菜单" & return & return & \
    "## 凉菜" & return & return & \
    "- [ ] 凉拌黄瓜" & return & \
    "- [ ] 口水鸡" & return & return & \
    "## 热菜" & return & return & \
    "- [ ] 红烧肉" & return & \
    "- [ ] 清蒸鱼"
```

## Troubleshooting

### Permission Issues
If script fails with permission error:
1. Open System Preferences > Security & Privacy > Privacy
2. Select "Accessibility" or "Automation"
3. Ensure Terminal/your app has permission to control Notes

### Script Not Found
Ensure the script path is correct:
```bash
osascript /full/path/to/scripts/notes_manager.scpt ...
```

### Content Too Long
For very long content, write to a file first:
```bash
echo "long content" > /tmp/note_content.txt
osascript -e "... read file ..."
```