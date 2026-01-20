-- Shop event recording functions

-- Initialize shop events array for current ante
Jokergram.ensure_shop_events = function()
  if not Jokergram.RUN_HISTORY then Jokergram.RUN_HISTORY = {} end
  if not Jokergram.RUN_HISTORY[G.SETTINGS.profile] then Jokergram.RUN_HISTORY[G.SETTINGS.profile] = {} end

  local current_run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]]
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
Jokergram.record_purchase = function(card, cost)
  local shop_events = Jokergram.ensure_shop_events()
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
    card = Jokergram.serialize_card(card),
    card_type = card_type,
    cost = cost
  })

  Jokergram.save_run_history(G.SETTINGS.profile)
end

-- Record a sale
Jokergram.record_sale = function(card, value)
  local shop_events = Jokergram.ensure_shop_events()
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
    card = Jokergram.serialize_card(card),
    card_type = card_type,
    value = value
  })

  Jokergram.save_run_history(G.SETTINGS.profile)
end

-- Record a reroll
Jokergram.record_reroll = function(cost)
  local shop_events = Jokergram.ensure_shop_events()
  if not shop_events then return end

  table.insert(shop_events, {
    action = 'reroll',
    cost = cost
  })

  Jokergram.save_run_history(G.SETTINGS.profile)
end
