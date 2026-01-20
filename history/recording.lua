-- card serialization

Jokergram.table_difference = function(default, actual)
  if default == actual then
    return nil
  elseif actual == nil then
    return '_-' -- magic value that symolizes deletion
  elseif type(default) ~= type(actual) or type(actual) ~= 'table' then
    return copy_table(actual)
  end
  -- types are both table
  local diff = {}
  for k, v in pairs(default) do
    if actual[k] == nil then
      diff[k] = '_-' -- magic value that symolizes deletion
    end
  end
  for k, v in pairs(actual) do
    if default[k] == v then
    elseif type(default) ~= type(actual) or type(actual) ~= 'table' then
      diff[k] = copy_table(v)
    else
      if Jokergram.table_difference(default[k], actual[k]) then
        diff[k] = v -- we just save the whole table for simplicity
      end
    end
  end
  return next(diff) and diff or nil
end

local BASE_VALUE = {'A','2','3','4','5','6','7','8','9','T','J','Q','K','A'}
local ABILITY_BASE_KEY = {'mult', 'h_mult', 'h_x_mult', 'h_dollars', 'p_dollars', 't_mult, t_chips', 'h_size', 'd_size', 'perma_bonus',
  'driver_tally', 'steel_tally', 'nine_tally', 'stone_tally', {'x_mult', 'Xmult', 1}
}

Jokergram.serialize_card = function(card)
  local center = card.config.center
  local ability = card.ability
  local ability_difference = {
    extra = Jokergram.table_difference(center.config.extra, ability.extra) or nil
  }
  for _, base in ipairs(ABILITY_BASE_KEY) do
    local base_key = type(base) == 'string' and base or base[1]
    local center_key = type(base) == 'string' and base or base[2]
    local default = type(base) == 'string' and 0 or (base[3] or 0)
    if center.config[center_key] == nil or center.config[center_key] == default then
      ability_difference[base_key] = (ability[base_key] ~= nil and ability[base_key] ~= default) and ability[base_key] or nil
    elseif ability[base_key] ~= center.config[center_key] then
      ability_difference[base_key] = ability[base_key]
    end
  end
  if card.base and (ability.set == 'Enhanced' or ability.set == 'Default') then
    return {
      f = card.base.suit:sub(1,1) .. '_' .. BASE_VALUE[card.base.id],
      m = ability.set == 'Enhanced' and center.key or nil,
      e = card.edition and card.edition.type or nil,
      s = card.seal or nil,
      d = card.debuff and 1 or nil,
      a = next(ability_difference) and ability_difference or nil,
    }
  elseif card.ability.set == 'Joker' then
    return {
      k = center.key,
      e = card.edition and card.edition.type or nil,
      a = ability_difference,
    }
  elseif card.ability.set == 'Planet' or card.ability.set == 'Tarot' or
         card.ability.set == 'Spectral' or card.ability.set == 'Voucher' or
         card.ability.set == 'Booster' then
    return {
      k = center.key,
      e = card.edition and card.edition.type or nil,
    }
  end
end

Jokergram.serialize_card_list = function(list)
  local result = {}
  for _, card in ipairs(list) do
    table.insert(result, Jokergram.serialize_card(card))
  end
  return result
end

------------------------------
-- GAME HOOKS AND RECORDING --
------------------------------

Jokergram.hand_recording = nil

Jokergram.hand_started = function()
  Jokergram.hand_recording = {}
end

Jokergram.get_new_run_record = function()
  local back_key = G.GAME.selected_back.effect.center.key
  ---@type string
  local back_loc = G.GAME.selected_back.loc_name
  if select(2, back_loc:find(' Deck')) == #back_loc then back_loc = back_loc:sub(1, #back_loc - 5) end
  -- TODO other languages
  return {
    name = back_loc .. ' #' .. (Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[G.SETTINGS.profile] and #Jokergram.RUN_HISTORY[G.SETTINGS.profile] or '?'),
    back = back_key,
    seed = G.GAME.pseudorandom.seed,
    ante_reached = G.GAME.round_resets and G.GAME.round_resets.ante or 1,
    high_score = 0,
    antes = {},
  }
end

-- Get or create current ante record
Jokergram.get_current_ante_record = function(ante)
  if not Jokergram.RUN_HISTORY then Jokergram.RUN_HISTORY = {} end
  if not Jokergram.RUN_HISTORY[G.SETTINGS.profile] then Jokergram.RUN_HISTORY[G.SETTINGS.profile] = {} end
  if not next(Jokergram.RUN_HISTORY[G.SETTINGS.profile]) then
    table.insert(Jokergram.RUN_HISTORY[G.SETTINGS.profile], Jokergram.get_new_run_record())
  elseif Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]] == false then
    Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]] = Jokergram.get_new_run_record()
  end

  local current_run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]]
  if not current_run.antes[ante] then
    current_run.antes[ante] = {phases = {}}
  end

  return current_run.antes[ante]
end

-- Get or create current blind phase
Jokergram.get_current_blind_phase = function(ante, blind_key)
  local ante_record = Jokergram.get_current_ante_record(ante)

  -- Check if last phase is this blind
  if #ante_record.phases > 0 then
    local last_phase = ante_record.phases[#ante_record.phases]
    if last_phase.type == 'blind' and last_phase.blind == blind_key then
      return last_phase
    end
  end

  -- Create new blind phase
  local new_phase = {
    type = 'blind',
    blind = blind_key,
    hands = {},
    joker_events = {}
  }
  table.insert(ante_record.phases, new_phase)
  return new_phase
end

-- Get or create current shop phase
Jokergram.get_current_shop_phase = function(ante)
  local ante_record = Jokergram.get_current_ante_record(ante)

  -- Check if last phase is a shop
  if #ante_record.phases > 0 then
    local last_phase = ante_record.phases[#ante_record.phases]
    if last_phase.type == 'shop' then
      return last_phase
    end
  end

  -- Create new shop phase
  local new_phase = {
    type = 'shop',
    events = {},
    joker_events = {}
  }
  table.insert(ante_record.phases, new_phase)
  return new_phase
end

-- makes sure last element of run history is false - either keep if it already has false, or insert new
Jokergram.mark_new_run_record = function()
  if not Jokergram.RUN_HISTORY then Jokergram.RUN_HISTORY = {} end
  if not Jokergram.RUN_HISTORY[G.SETTINGS.profile] then Jokergram.RUN_HISTORY[G.SETTINGS.profile] = {} end
  -- already marked
  if Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]] ~= false then
    table.insert(Jokergram.RUN_HISTORY[G.SETTINGS.profile], false)
  end
end

-- DEPRECATED: Use get_current_blind_phase instead
-- Kept for compatibility during transition
Jokergram.get_current_blind_record = function(ante, blind)
  return Jokergram.get_current_blind_phase(ante, blind)
end

Jokergram.hand_finalized = function(mult, chip, scoring_hand, hand_name)
  local total_score = math.floor(mult * chip)
  local hand_type = G.GAME.hands[hand_name == 'Royal Flush' and 'Straight Flush' or hand_name]
  local hand = {
    score = {
      mult = mult,
      chip = chip,
      score = total_score,
      hand = hand_name,
      lvl = hand_type and hand_type.level or 1
    },
    jokers = Jokergram.serialize_card_list(G.jokers.cards),
    played = Jokergram.serialize_card_list(scoring_hand),
    held = Jokergram.serialize_card_list(G.hand.cards)
  }

  local target_blind = Jokergram.get_current_blind_record(G.GAME.round_resets.ante, G.GAME.round_resets.blind.key)
  table.insert(target_blind.hands, hand)

  local current_run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]]
  if not current_run.high_score or total_score > current_run.high_score then
    current_run.high_score = total_score
  end

  -- Update ante_reached to track progression
  local current_ante = G.GAME.round_resets.ante
  if current_ante and (not current_run.ante_reached or current_ante > current_run.ante_reached) then
    current_run.ante_reached = current_ante
  end

  Jokergram.hand_recording = nil -- unused for now
  Jokergram.save_run_history(G.SETTINGS.profile)
end

Jokergram.run_reset = function()
  -- JSON export happens in the game over hook, not here
  Jokergram.mark_new_run_record()
  Jokergram.save_run_history(G.SETTINGS.profile)
end
