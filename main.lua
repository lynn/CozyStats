---@diagnostic disable missing-field

-- mod globals
Jokergram = {} ---@type Jokergram


-- Initialize the mod
Jokergram.init = function (self)
    -- initialize globals
    self.UI = {}
    self.original = {}
    self.utils = {}
    self.config = {}  -- runtime

    self.mod = SMODS.current_mod
    self.mod_id = self.mod.id or "Jokergram"

    -- store a instance of self
    self.utils.parent = function () return self end

    -- save init configuration
    --SMODS.save_mod_config(self.mod)
end

-- Jokergram setup
Jokergram:init()

-- dynamically load and execute a file from the mod directory
Jokergram.include = function (filename)
    SMODS.load_file(filename, Jokergram.mod_id)()
end

Jokergram.table_keys = function (inTable)
  local keys = {}
  for k, _ in pairs(inTable) do
    table.insert(keys, k)
  end
  table.sort(keys)
  return keys
end

Jokergram.table_size = function (inTable)
  local size = 0
  for _,_ in pairs(inTable) do
    size = size + 1
  end
  return size
end

Jokergram.print_primitive = function(v)
    if type(v) == 'string' then
        return '"' .. v .. '"'
    elseif type(v) == 'number' then
        return v
    elseif type(v) == 'boolean' then
        return v and 'true' or 'false'
    elseif type(v) == 'nil' then
        return 'nil'
    end
end

Jokergram.debug_print_context = function(context, prefix, max_depth, recurse)
    if type(context) == 'number' or type(context) == 'string' or type(context) == 'boolean' then
        sendInfoMessage((prefix or 'debug_print_context') .. ' (type: ' .. type(context) .. '):: ' .. Jokergram.print_primitive(context))
        return
    elseif (type(context) ~= 'table') then
        sendInfoMessage((prefix or 'debug_print_context') .. ' invalid type ' .. type(context) .. '!!')
        return
    end
    local printed = recurse and '' or (prefix or 'debug_print_context') .. '::  '
    for k,v in pairs(context) do
        printed = printed .. '\n' .. (recurse or '    ') .. k .. ': '
        if type(v) == 'string' or type(v) == 'number' or type(v) == 'boolean' then
            printed = printed .. Jokergram.print_primitive(v)
        elseif type(v) == 'table' and max_depth and max_depth > 0 then
            printed = printed .. '{' ..
                Jokergram.debug_print_context(v, nil, max_depth - 1, (recurse or '    ')..'    ')..
            '}'
        else
            printed = printed .. type(v)
        end
        printed = printed .. ';'
    end
    if recurse then
        return printed
    else
        sendInfoMessage(printed)
    end
end

Jokergram.get_page_name_table = function(pages)
  local page_names = {}
  if pages < 1 then
    pages = 1
  end
  for i = 1, pages do
    table.insert(page_names, localize('k_page')..' '..tostring(i)..'/'..tostring(pages))
  end
  return page_names
end

Jokergram.emplace_overlay_object = function(UIE_ID, new_object_callback)
  Jokergram.emplace_ui_object(UIE_ID, new_object_callback, G.OVERLAY_MENU)
end

Jokergram.emplace_ui_object = function(UIE_ID, new_object_callback, root)
  if root then
    local uie = root:get_UIE_by_ID(UIE_ID)
    if uie then
      if uie.config.object then
        uie.config.object:remove()
      end
      new_object_callback(uie)
    end
  end
end

G.FUNCS.nop = function(e) end

Jokergram.include("ui/inject_main_menu.lua") -- inserts history button and thins other buttons to fit
Jokergram.include("ui/inject_text_box.lua") -- simplified Jokergram custom textbox that works inside dynamic object properly

--remove the "--" at the beginning of the line below to enable experimental Card Stats box
--Jokergram.include("ui/used_cards.lua") -- enhanced Card Stats box

Jokergram.include("history/fake.lua") -- testing history
Jokergram.include("history/file.lua") -- save, reset, load run history
Jokergram.include("history/json_export.lua") -- JSON export functionality
Jokergram.include("history/recording.lua") -- hooks to write game progress into history
Jokergram.include("history/shop_recording.lua") -- hooks to write shop events into history
Jokergram.include("history/joker_events.lua") -- hooks to track all joker additions/removals
Jokergram.include("ui/run_history.lua") -- run history

Jokergram.load_run_history(G.SETTINGS.profile)

-- Jokergram.include("tests.lua")
