-- Shop event recording functions

-- Initialize shop events array for current ante
CozyStats.ensure_shop_events = function()
  if not CozyStats.RUN_HISTORY then CozyStats.RUN_HISTORY = {} end
  if not CozyStats.RUN_HISTORY[G.SETTINGS.profile] then CozyStats.RUN_HISTORY[G.SETTINGS.profile] = {} end

  local current_run = CozyStats.RUN_HISTORY[G.SETTINGS.profile][#CozyStats.RUN_HISTORY[G.SETTINGS.profile]]
  if not current_run or current_run == false then
    return nil
  end

  if not G.GAME or not G.GAME.round_resets then
    return nil
  end

  local ante = G.GAME.round_resets.ante
  if not ante then
    return nil
  end

  -- Ensure ante record exists
  if not current_run.antes[ante] then
    current_run.antes[ante] = {blinds = {}, shop_events = {}}
  end

  -- Ensure shop_events array exists at ante level
  if not current_run.antes[ante].shop_events then
    current_run.antes[ante].shop_events = {}
  end

  return current_run.antes[ante].shop_events
end

-- Record a purchase
CozyStats.record_purchase = function(card, cost)
  local shop_events = CozyStats.ensure_shop_events()
  if not shop_events then return end

  local card_type = 'unknown'
  if card.ability.set == 'Joker' then
    card_type = 'joker'
  elseif card.ability.set == 'Default' or card.ability.set == 'Enhanced' then
    card_type = 'playing_card'
  elseif card.ability.consumeable then
    if card.config.center.set == 'Planet' then
      card_type = 'planet'
    elseif card.config.center.set == 'Tarot' then
      card_type = 'tarot'
    elseif card.config.center.set == 'Spectral' then
      card_type = 'spectral'
    else
      card_type = 'consumeable'
    end
  elseif card.ability.set == 'Voucher' then
    card_type = 'voucher'
  elseif card.ability.set == 'Booster' then
    card_type = 'booster'
  end

  table.insert(shop_events, {
    action = 'purchase',
    card = CozyStats.serialize_card(card),
    card_type = card_type,
    cost = cost
  })

  CozyStats.save_run_history(G.SETTINGS.profile)
end

-- Record a sale
CozyStats.record_sale = function(card, value)
  local shop_events = CozyStats.ensure_shop_events()
  if not shop_events then return end

  local card_type = 'unknown'
  if card.ability.set == 'Joker' then
    card_type = 'joker'
  elseif card.ability.set == 'Default' or card.ability.set == 'Enhanced' then
    card_type = 'playing_card'
  elseif card.ability.consumeable then
    if card.config.center.set == 'Planet' then
      card_type = 'planet'
    elseif card.config.center.set == 'Tarot' then
      card_type = 'tarot'
    elseif card.config.center.set == 'Spectral' then
      card_type = 'spectral'
    else
      card_type = 'consumeable'
    end
  end

  table.insert(shop_events, {
    action = 'sell',
    card = CozyStats.serialize_card(card),
    card_type = card_type,
    value = value
  })

  CozyStats.save_run_history(G.SETTINGS.profile)
end

-- Record a reroll
CozyStats.record_reroll = function(cost)
  local shop_events = CozyStats.ensure_shop_events()
  if not shop_events then return end

  table.insert(shop_events, {
    action = 'reroll',
    cost = cost
  })

  CozyStats.save_run_history(G.SETTINGS.profile)
end
