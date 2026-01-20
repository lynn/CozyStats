-- JSON export functionality

-- Convert a Lua value to JSON string (minified)
CozyStats.to_json = function(value)
  if value == nil then
    return "null"
  elseif type(value) == "boolean" then
    return value and "true" or "false"
  elseif type(value) == "number" then
    return tostring(value)
  elseif type(value) == "string" then
    -- Escape special characters
    value = value:gsub("\\", "\\\\")
    value = value:gsub('"', '\\"')
    value = value:gsub("\n", "\\n")
    value = value:gsub("\r", "\\r")
    value = value:gsub("\t", "\\t")
    return '"' .. value .. '"'
  elseif type(value) == "table" then
    -- Check if it's an array (consecutive integer keys starting from 1)
    local is_array = true
    local max_index = 0
    local count = 0
    for k, _ in pairs(value) do
      count = count + 1
      if type(k) ~= "number" or k < 1 or k ~= math.floor(k) then
        is_array = false
        break
      end
      max_index = math.max(max_index, k)
    end
    if is_array and count ~= max_index then
      is_array = false
    end

    if is_array then
      -- Array format
      if next(value) == nil then
        return "[]"
      end
      local result = "["
      for i = 1, max_index do
        result = result .. CozyStats.to_json(value[i])
        if i < max_index then
          result = result .. ","
        end
      end
      result = result .. "]"
      return result
    else
      -- Object format
      if next(value) == nil then
        return "{}"
      end
      local result = "{"
      local keys = {}
      for k in pairs(value) do
        table.insert(keys, k)
      end
      table.sort(keys, function(a, b)
        -- Sort numbers first, then strings
        if type(a) == "number" and type(b) == "number" then
          return a < b
        elseif type(a) == "number" then
          return true
        elseif type(b) == "number" then
          return false
        else
          return tostring(a) < tostring(b)
        end
      end)

      for i, k in ipairs(keys) do
        local key_str = type(k) == "string" and CozyStats.to_json(k) or '"' .. tostring(k) .. '"'
        result = result .. key_str .. ":" .. CozyStats.to_json(value[k])
        if i < #keys then
          result = result .. ","
        end
      end
      result = result .. "}"
      return result
    end
  else
    return '"' .. tostring(value) .. '"'
  end
end

-- Get a sanitized filename component from deck name
CozyStats.sanitize_filename = function(str)
  -- Remove/replace characters that are problematic in filenames
  str = str:gsub("[/\\:*?\"<>|]", "_")
  str = str:gsub("%s+", "_")
  return str
end

-- Generate filename for JSON log
CozyStats.generate_json_filename = function(run_record)
  local timestamp = os.date("%Y%m%d-%H%M%S")

  -- Get deck name from the run record name (e.g., "Red Deck #1" -> "Red_Deck")
  local deck_name = run_record.name or "Unknown"
  -- Remove the run number suffix (e.g., " #1")
  deck_name = deck_name:gsub("%s*#%d+$", "")
  deck_name = CozyStats.sanitize_filename(deck_name)

  -- Get stake name
  local stake = "nostake"
  if G.GAME and G.GAME.stake then
    local stake_names = {"white", "red", "green", "black", "blue", "purple", "orange", "gold"}
    stake = stake_names[G.GAME.stake] or ("stake" .. G.GAME.stake)
  end

  return timestamp .. "-" .. deck_name .. "-" .. stake .. ".json"
end

-- Export a run to JSON file
CozyStats.export_run_to_json = function(run_record, profile)
  if not run_record or run_record == false then
    return
  end

  -- Ensure logs directory exists
  local profile_str = tostring(profile or 1)
  local logs_dir = profile_str .. "/logs"
  if not love.filesystem.getInfo(logs_dir) then
    love.filesystem.createDirectory(logs_dir)
  end

  -- Generate filename
  local filename = CozyStats.generate_json_filename(run_record)
  local filepath = logs_dir .. "/" .. filename

  -- Convert to JSON (minified)
  local json_str = CozyStats.to_json(run_record)

  -- Write file
  local success, message = love.filesystem.write(filepath, json_str)

  if success then
    sendInfoMessage("[CozyStats] Exported run to " .. filepath)
  else
    sendInfoMessage("[CozyStats] Failed to export run: " .. tostring(message))
  end

  return success
end
