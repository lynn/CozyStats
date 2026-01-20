-- Shop event recording functions

-- Get current shop phase events array
Jokergram.get_current_shop_events = function()
  if not G.GAME or not G.GAME.round_resets then
    return nil
  end

  local ante = G.GAME.round_resets.ante
  if not ante then
    return nil
  end

  local shop_phase = Jokergram.get_current_shop_phase(ante)
  return shop_phase and shop_phase.events or nil
end

-- Record a purchase
Jokergram.record_purchase = function(card, cost)
  local shop_events = Jokergram.get_current_shop_events()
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
  local shop_events = Jokergram.get_current_shop_events()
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
  local shop_events = Jokergram.get_current_shop_events()
  if not shop_events then return end

  table.insert(shop_events, {
    action = 'reroll',
    cost = cost
  })

  Jokergram.save_run_history(G.SETTINGS.profile)
end
