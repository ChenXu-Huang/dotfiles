-- Keep behavior in sync with:
--   .agents/skills/eisvogel/SKILL.md (template, front matter, and image/block-link rules)
--   docs/architecture.md (pandoc pipeline and resource root resolution)
-- Installed copies linked by scripts/setup.ps1 and scripts/setup.sh:
--   %APPDATA%\pandoc\defaults\convert.lua
--   ${XDG_DATA_HOME:-~/.local/share}/pandoc/defaults/convert.lua

local function path_exists(path)
    local handle = io.open(path, "r")
    if handle then
        handle:close()
        return true
    end
    return pcall(pandoc.system.with_working_directory, path, function() end)
end

local function find_project_root(start)
    local dir = start
    while dir do
        if path_exists(pandoc.path.join({ dir, ".git" })) then
            return dir
        end
        local parent = pandoc.path.directory(dir)
        if parent == dir then
            return nil
        end
        dir = parent
    end
    return nil
end

local function document_dir()
    local cwd = pandoc.system.get_working_directory()
    local input = PANDOC_STATE.input_files[1]
    if not input or input == "-" then
        return cwd
    end
    if not pandoc.path.is_absolute(input) then
        input = pandoc.path.join({ cwd, input })
    end
    return pandoc.path.directory(input)
end

local function metadata_path(meta, name)
    local value = meta[name]
    if value == nil then
        return nil
    end
    local path = pandoc.utils.stringify(value)
    if path == "" then
        return nil
    end
    return path
end

local function with_trailing_separator(path)
    return pandoc.path.normalize(path):gsub("[/\\]+$", "") .. "/"
end

local function resolve_resource_base(meta)
    local start = document_dir()
    local root = find_project_root(start) or start
    local option = metadata_path(meta, "resource_root")

    if option then
        if pandoc.path.is_absolute(option) then
            return option
        end
        return pandoc.path.join({ root, option })
    end

    return pandoc.path.join({ root, "assets" })
end

local function resolve_embed_relative(filename)
    local relative = filename:gsub("^[/\\]+", "")
    return relative:gsub("^assets[/\\]+", "")
end

local function resolve_resource_root(meta)
    local prefix = with_trailing_separator(resolve_resource_base(meta))

    return function(filename)
        return prefix .. resolve_embed_relative(filename)
    end
end

local resolve_resource = resolve_resource_root({})

local function Configure(meta)
    resolve_resource = resolve_resource_root(meta)
end

local function ImageSyntax(elem)
    local pattern = "!%[%[([^%]]+)%]%]"
    local startIdx, endIdx, innerContent = elem.text:find(pattern)

    if innerContent then
        local filename = innerContent
        local width = nil

        local pipeIdx = innerContent:find("|", 1, true)
        if pipeIdx then
            filename = innerContent:sub(1, pipeIdx - 1)
            width = innerContent:sub(pipeIdx + 1)
        end

        local src = resolve_resource(filename)
        local attr = pandoc.Attr()
        if width then
            attr.attributes["width"] = width
        end

        local img = pandoc.Image({}, src, "", attr)
        local prefix = elem.text:sub(1, startIdx - 1)
        local suffix = elem.text:sub(endIdx + 1)

        local result = pandoc.List()
        if prefix ~= "" then result:insert(pandoc.Str(prefix)) end
        result:insert(img)
        if suffix ~= "" then result:insert(pandoc.Str(suffix)) end

        return result
    end
    return nil
end

local function FilterTags(elem)
    if elem.text:match("^#%a+") then
        return {}
    end
    return nil
end

local heading_ids = {}

local function CollectHeaders(elem)
    heading_ids[pandoc.utils.stringify(elem.content)] = elem.identifier
end

local function block_anchor(tag)
    return "block-" .. tag
end

local function append_all(target, items)
    for _, item in ipairs(items) do
        target:insert(item)
    end
end

local function text_to_inlines(text)
    local result = pandoc.List()
    local i = 1
    while i <= #text do
        local space = text:find(" ", i, true)
        if not space then
            result:insert(pandoc.Str(text:sub(i)))
            break
        end
        if space > i then
            result:insert(pandoc.Str(text:sub(i, space - 1)))
        end
        result:insert(pandoc.Space())
        i = space + 1
    end
    return result
end

local function wikilink_inlines(inner)
    local pipe = inner:find("|", 1, true)
    local target = inner
    local alias = nil
    if pipe then
        target = inner:sub(1, pipe - 1)
        alias = inner:sub(pipe + 1)
    end

    local tag = target:match("^#%^([%w_-]+)$")
    if tag then
        local label = alias
        if not label or label == "" then
            label = tag
        end
        local result = pandoc.List()
        result:insert(pandoc.Link(text_to_inlines(label), "#" .. block_anchor(tag)))
        return result
    end

    local heading = target:match("^#(.+)$")
    if heading then
        local label = alias
        if not label or label == "" then
            label = heading
        end
        local id = heading_ids[heading]
        if id then
            local result = pandoc.List()
            result:insert(pandoc.Link(text_to_inlines(label), "#" .. id))
            return result
        end
        return text_to_inlines(label)
    end

    local label = alias
    if not label or label == "" then
        label = target
    end
    return text_to_inlines(label)
end

local function convert_wikilinks(text)
    local result = pandoc.List()
    local pos = 1
    while true do
        local open = text:find("[[", pos, true)
        if not open then
            append_all(result, text_to_inlines(text:sub(pos)))
            break
        end
        local close = text:find("]]", open + 2, true)
        if not close then
            append_all(result, text_to_inlines(text:sub(pos)))
            break
        end
        if open > pos and text:sub(open - 1, open - 1) == "!" then
            append_all(result, text_to_inlines(text:sub(pos, close + 1)))
        else
            if open > pos then
                append_all(result, text_to_inlines(text:sub(pos, open - 1)))
            end
            append_all(result, wikilink_inlines(text:sub(open + 2, close - 1)))
        end
        pos = close + 2
    end
    return result
end

local function process_content(inlines)
    local result = pandoc.List()
    local run = {}
    local function flush_run()
        if #run == 0 then
            return
        end
        local parts = {}
        for _, elem in ipairs(run) do
            if elem.t == "Str" then
                parts[#parts + 1] = elem.text
            else
                parts[#parts + 1] = " "
            end
        end
        append_all(result, convert_wikilinks(table.concat(parts)))
        run = {}
    end

    for _, elem in ipairs(inlines) do
        if elem.t == "Str" or elem.t == "Space" then
            run[#run + 1] = elem
        else
            flush_run()
            result:insert(elem)
        end
    end
    flush_run()
    return result
end

local function extract_block_id(inlines)
    local count = #inlines
    if count == 0 then
        return nil, inlines
    end
    local last = inlines[count]
    if last.t ~= "Str" then
        return nil, inlines
    end
    local tag = last.text:match("^%^([%w_-]+)$")
    if not tag then
        return nil, inlines
    end
    local remove = 1
    if count >= 2 then
        local prev = inlines[count - 1]
        if prev.t ~= "Space" and prev.t ~= "SoftBreak" then
            return nil, inlines
        end
        remove = 2
    end
    local kept = pandoc.List()
    for i = 1, count - remove do
        kept:insert(inlines[i])
    end
    return tag, kept
end

local function ProcessBlock(elem)
    local tag, content = extract_block_id(elem.content)
    local converted = process_content(content)
    if tag then
        local anchored = pandoc.List()
        anchored:insert(pandoc.Span({}, pandoc.Attr(block_anchor(tag))))
        append_all(anchored, converted)
        converted = anchored
    end
    elem.content = pandoc.Inlines(converted)
    return elem
end

local function ProcessHeader(elem)
    elem.content = pandoc.Inlines(process_content(elem.content))
    return elem
end

return {
    { Meta = Configure, Str = FilterTags },
    { Str = ImageSyntax },
    { Header = CollectHeaders },
    { Para = ProcessBlock, Plain = ProcessBlock, Header = ProcessHeader }
}
