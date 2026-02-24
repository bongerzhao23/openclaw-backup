-- Apple Notes Manager
-- 用于管理 Apple 备忘录的 AppleScript 工具

-- 创建或获取文件夹
on getOrCreateFolder(folderName)
    tell application "Notes"
        try
            return first folder whose name is folderName
        on error
            return make new folder with properties {name:folderName}
        end try
    end tell
end getOrCreateFolder

-- 在指定文件夹创建笔记
on createNoteInFolder(folderName, noteTitle, noteBody)
    tell application "Notes"
        activate
        set targetFolder to getOrCreateFolder(folderName)
        
        -- 删除同名旧笔记
        try
            set oldNotes to every note of targetFolder whose name is noteTitle
            repeat with oldNote in oldNotes
                delete oldNote
            end repeat
        end try
        
        -- 创建新笔记
        set newNote to make new note at targetFolder with properties {name:noteTitle, body:noteBody}
        return "已创建笔记：" & noteTitle & " 在文件夹：" & folderName
    end tell
end createNoteInFolder

-- 创建笔记（不指定文件夹）
on createNote(noteTitle, noteBody)
    tell application "Notes"
        activate
        
        -- 删除同名旧笔记
        try
            set oldNotes to every note whose name is noteTitle
            repeat with oldNote in oldNotes
                delete oldNote
            end repeat
        end try
        
        set newNote to make new note with properties {name:noteTitle, body:noteBody}
        return "已创建笔记：" & noteTitle
    end tell
end createNote

-- 搜索笔记
on searchNotes(searchTerm)
    tell application "Notes"
        set foundNotes to {}
        repeat with aNote in notes
            if name of aNote contains searchTerm or body of aNote contains searchTerm then
                set end of foundNotes to (name of aNote)
            end if
        end repeat
        return foundNotes
    end tell
end searchNotes

-- 更新现有笔记
on updateNote(noteTitle, newBody)
    tell application "Notes"
        try
            set targetNote to first note whose name is noteTitle
            set body of targetNote to newBody
            return "已更新笔记：" & noteTitle
        on error
            return "未找到笔记：" & noteTitle
        end try
    end tell
end updateNote

-- 主逻辑 - 根据参数执行不同操作
on run argv
    if (count of argv) < 1 then
        return "用法: osascript notes_manager.scpt <action> [args...]"
    end if
    
    set action to item 1 of argv
    
    if action is "create" then
        if (count of argv) >= 3 then
            set noteTitle to item 2 of argv
            set noteBody to item 3 of argv
            return createNote(noteTitle, noteBody)
        else
            return "缺少参数：create <标题> <内容>"
        end if
        
    else if action is "create-in-folder" then
        if (count of argv) >= 4 then
            set folderName to item 2 of argv
            set noteTitle to item 3 of argv
            set noteBody to item 4 of argv
            return createNoteInFolder(folderName, noteTitle, noteBody)
        else
            return "缺少参数：create-in-folder <文件夹> <标题> <内容>"
        end if
        
    else if action is "search" then
        if (count of argv) >= 2 then
            set searchTerm to item 2 of argv
            return searchNotes(searchTerm)
        else
            return "缺少参数：search <搜索词>"
        end if
        
    else if action is "update" then
        if (count of argv) >= 3 then
            set noteTitle to item 2 of argv
            set newBody to item 3 of argv
            return updateNote(noteTitle, newBody)
        else
            return "缺少参数：update <标题> <新内容>"
        end if
        
    else
        return "未知操作：" & action & "。可用操作：create, create-in-folder, search, update"
    end if
end run