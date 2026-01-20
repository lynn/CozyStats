-- Joker event tracking - hooks into CardArea to catch all joker additions/removals
-- This catches: shop purchases, Riff Raff, Madness, Invisible Joker, etc.

-- Get current phase's joker events array
-- Works for both shop and blind phases
Jokergram.get_current_joker_events = function()
  if not G.GAME or not G.GAME.round_resets then
    return nil
  end

  local ante = G.GAME.round_resets.ante
  if not ante then
    return nil
  end

  local ante_record = Jokergram.get_current_ante_record(ante)
  if not ante_record or not ante_record.phases then
    return nil
  end

  -- Check if we're currently in a blind (playing hands)
  if G.GAME.round_resets.blind then
    local blind_phase = Jokergram.get_current_blind_phase(ante, G.GAME.round_resets.blind.key)
    return blind_phase and blind_phase.joker_events or nil
  end

  -- Otherwise we're in shop or between phases
  -- Check if last phase exists and add to it
  if #ante_record.phases > 0 then
    local last_phase = ante_record.phases[#ante_record.phases]
    if not last_phase.joker_events then
      last_phase.joker_events = {}
    end
    return last_phase.joker_events
  end

  -- Fallback: create a blind phase if nothing exists yet
  local blind_key = G.GAME.round_resets.blind and G.GAME.round_resets.blind.key or 'bl_small'
  local blind_phase = Jokergram.get_current_blind_phase(ante, blind_key)
  return blind_phase and blind_phase.joker_events or nil
end

-- Record a joker being added to the joker area
Jokergram.record_joker_added = function(card)
  local joker_events = Jokergram.get_current_joker_events()
  if not joker_events then return end

  table.insert(joker_events, {
    action = 'added',
    card = Jokergram.serialize_card(card),
    -- Record current joker state after addition
    joker_count = #G.jokers.cards
  })

  Jokergram.save_run_history(G.SETTINGS.profile)
end

-- Record a joker being removed from the joker area
Jokergram.record_joker_removed = function(card)
  local joker_events = Jokergram.get_current_joker_events()
  if not joker_events then return end

  table.insert(joker_events, {
    action = 'removed',
    card = Jokergram.serialize_card(card),
    -- Record current joker state before removal (still includes this card)
    joker_count = #G.jokers.cards - 1
  })

  Jokergram.save_run_history(G.SETTINGS.profile)
end

-- Hook into CardArea:emplace to catch joker additions
if not Jokergram.original.CardArea_emplace then
  Jokergram.original.CardArea_emplace = CardArea.emplace
  CardArea.emplace = function(self, card, location_override, stay_flipped)
    local result = Jokergram.original.CardArea_emplace(self, card, location_override, stay_flipped)

    -- Only track if this is the joker area and we're adding a joker
    if self == G.jokers and card and card.ability and card.ability.set == 'Joker' then
      Jokergram.record_joker_added(card)
    end

    return result
  end
end

-- Hook into CardArea:remove_card to catch joker removals
if not Jokergram.original.CardArea_remove_card then
  Jokergram.original.CardArea_remove_card = CardArea.remove_card
  CardArea.remove_card = function(self, card, discarded_only)
    -- Record BEFORE removing so we can still access card data
    if self == G.jokers and card and card.ability and card.ability.set == 'Joker' then
      Jokergram.record_joker_removed(card)
    end

    return Jokergram.original.CardArea_remove_card(self, card, discarded_only)
  end
end
