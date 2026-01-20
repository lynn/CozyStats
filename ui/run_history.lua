local RUNS_PER_PAGE = 8
local is_main_menu_shown = true
local run_count = 0
local chosen_run = nil
local chosen_play = {
  ante_id = 1, ante = 1, blind = 1, hand = 1, ante_max = 1, ante_names = {}
}
local paging_table = {
  ante = '',
  blind = '',
  hand = ''
}
local current_hand_info_table = {
  active = true,
  score_text = '',
  mult_text = '',
  chip_text = '',
  hand_name = '',
  hand_level = 1,
}

-- TODO ante 0 and skipped antes?

-- Helper functions for phase-based structure
Jokergram.get_blind_phases = function(ante_record)
  local blind_phases = {}
  if ante_record and ante_record.phases then
    for _, phase in ipairs(ante_record.phases) do
      if phase.type == 'blind' then
        table.insert(blind_phases, phase)
      end
    end
  end
  return blind_phases
end

Jokergram.get_blind_phase_by_index = function(run, ante, blind_index)
  if not run or not run.antes or not run.antes[ante] then
    return nil
  end
  local blind_phases = Jokergram.get_blind_phases(run.antes[ante])
  return blind_phases[blind_index]
end

G.FUNCS.slide_in_run_history = function()
  --Jokergram.init_fake_history() -- debug testing values
  if G.STATE ~= G.STATES.MENU then return end
  -- slide out regular main menu!
  G.MAIN_MENU_UI.alignment.offset.y = 10
  G.MAIN_MENU_UI:align_to_major()
  G.PROFILE_BUTTON.alignment.offset.x = -10
  G.PROFILE_BUTTON:align_to_major()
  -- dissolve logo and card
  if G.title_top and G.title_top.cards and G.title_top.cards[1] then
    G.title_top.cards[1].dissolve = 0
    ease_value(G.title_top.cards[1], 'dissolve', 1, nil, nil, nil, 1.5)
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 1.6, blocking = false, blockable = false, no_delete = true,
      func = (function()
        if not is_main_menu_shown then
          G.title_top:hard_set_T(nil, -10) -- the card can be replaced by a new one so we probably need to hide the cardarea away
        end
        return true
      end)
    }))
  end
  if G.SPLASH_LOGO then
    G.SPLASH_LOGO.dissolve = 0
    ease_value(G.SPLASH_LOGO, 'dissolve', 1, nil, nil, nil, 1.5)
  end
  is_main_menu_shown = false
  Jokergram.create_run_history()
  Jokergram.run_history.alignment.offset.y = -0.2
  Jokergram.run_history:align_to_major()
end

G.FUNCS.slide_out_run_history = function()
  if G.STATE ~= G.STATES.MENU then return end
  -- slide out regular main menu!
  G.MAIN_MENU_UI.alignment.offset.y = 0
  G.MAIN_MENU_UI:align_to_major()
  G.PROFILE_BUTTON.alignment.offset.x = 0
  G.PROFILE_BUTTON:align_to_major()
  -- undissolve logo and card
  if G.title_top and G.title_top.cards and G.title_top.cards[1] then
    G.title_top.cards[1].dissolve = 1
    G.title_top:hard_set_T(nil, 3.16) -- idk where exactly this is and I don't care for now so it's just eyeballed experimentally
    ease_value(G.title_top.cards[1], 'dissolve', -1, nil, nil, nil, 1.5)
  end
  if G.SPLASH_LOGO then
    G.SPLASH_LOGO.dissolve = 1
    ease_value(G.SPLASH_LOGO, 'dissolve', -1, nil, nil, nil, 1.5)
  end
  is_main_menu_shown = true
  if Jokergram.run_history then
    Jokergram.run_history.alignment.offset.y = -13
    Jokergram.run_history:align_to_major()
  end
end

local CARD_SCALE = 0.85
local PAGER_BUTTON_SIZE = 0.54
local PAGER_BUTTON_COLOR = G.C.RED
local PAGER_TEXT_SIZE = 0.54

-- Creates the whole history window, prepared with empty objects for selecting a run
Jokergram.create_run_history = function()
  if Jokergram.run_history then
    Jokergram.run_history:remove()
  end
  chosen_run = nil
  current_hand_info_table.active = false -- Set to true once filled by run_list_choose
  run_count = Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[G.SETTINGS.profile] and #Jokergram.RUN_HISTORY[G.SETTINGS.profile] or 0
  if run_count > 0 and not Jokergram.RUN_HISTORY[G.SETTINGS.profile][#Jokergram.RUN_HISTORY[G.SETTINGS.profile]] then
    run_count = run_count - 1
  end
  Jokergram.run_history_jokers = CardArea(0,0,
    10*CARD_SCALE,
    G.CARD_H*CARD_SCALE,
    {card_w = CARD_SCALE*G.CARD_W, type = 'title_2', highlight_limit = 0})
  Jokergram.run_history_played = CardArea(0,0,
    10*CARD_SCALE,
    G.CARD_H*CARD_SCALE,
    {card_w = CARD_SCALE*G.CARD_W, type = 'play', highlight_limit = 0, card_limit = 5})
  Jokergram.run_history_held = CardArea(0,0,
    10*CARD_SCALE,
    G.CARD_H*CARD_SCALE,
    {card_w = CARD_SCALE*G.CARD_W, type = 'title_2', highlight_limit = 0})
  Jokergram.run_history = UIBox{
    definition = {
      n=G.UIT.ROOT, config = {align = "cm",colour = mix_colours(G.C.CLEAR, G.C.BLACK, 0.7), minw=20.4, minh=12, r=0.3, padding=0.2}, nodes={
        -- Left box (paging/selection)
        {n=G.UIT.C, config={align = "tm", minw=4.4, minh=11.6, colour = G.C.L_BLACK, r=0.3, padding=0.2}, nodes={
          {n=G.UIT.R, config={align = "cm", padding=0.2}, nodes={
            {n=G.UIT.T, config={text=localize('Jokergram_run_history'), colour = G.C.WHITE, scale = 0.55, shadow = true}}}},
          {n=G.UIT.R, config={align = "cm"}, nodes={
            UIBox_button({id = "run_history_back", minh = 0.75, minw = 4, col = true, button = "slide_out_run_history",
              colour = G.C.ORANGE, label = {localize('b_back')}, scale = 0.45})}},
          {n=G.UIT.R, config={align = "tm", minh=7.7}, nodes={
            {n=G.UIT.O, config={id = "run_list_page", object=Moveable()}}
          }},
          {n=G.UIT.R, config={align = "cm"}, nodes={
            {n=G.UIT.C, config={align = "cm"}, nodes={create_option_cycle({ -- page buttons
              scale = 0.8, h = 0.5, w = 3.2, options = Jokergram.get_page_name_table(math.ceil(run_count / RUNS_PER_PAGE)),
              opt_callback = 'create_run_list_page', current_option = 1,
              colour = G.C.RED, no_pips = true
          })}}}}
        }},
        -- Right box (actual run info)
        {n=G.UIT.C, config={align = "tm", minw=15, colour = G.C.L_BLACK, r=0.3, padding=0.1}, nodes={
          -- Header box
          {n=G.UIT.R, config={align = "cm", minw=14.8, minh=1}, nodes={
            {n=G.UIT.O, config={id = "run_header", minh=1, object=Moveable()}}
          }},
          -- Hand paging
          {n=G.UIT.R, config={align = "cm", minw=14.8}, nodes={
            {n=G.UIT.C, config={minw=0.1, minh=0.1}},
            {n=G.UIT.C, config={align = "cm"}, nodes={
              {n=G.UIT.R, config={align = "cm", minw=14.6, minh=0.8, func='update_run_hand_pager', colour = G.C.BLACK, r = 0.1, emboss = 0.04}, nodes={
                Jokergram.create_hand_pager_button('ante_l', '<'),
                Jokergram.create_hand_pager_text('ante', 2.5),
                Jokergram.create_hand_pager_button('ante_r', '>'),
                {n=G.UIT.C, config={minw=0.3, minh=0.1}},
                Jokergram.create_hand_pager_button('blind_l', '<'),
                Jokergram.create_hand_pager_text('blind', 2.5),
                Jokergram.create_hand_pager_button('blind_r', '>'),
                {n=G.UIT.C, config={minw=0.3, minh=0.1}},
                Jokergram.create_hand_pager_button('hand_l', '<'),
                Jokergram.create_hand_pager_text('hand', 2.5),
                Jokergram.create_hand_pager_button('hand_r', '>')
              }}
            }},
            {n=G.UIT.C, config={minw=0.1, minh=0.1}}
          }},
          -- Hand
          {n=G.UIT.R, config={align = "tm", minw=14.8, minh=8, padding=0.2}, nodes={
            Jokergram.get_run_hand_info_box(), -- hand score - no values are input as this reads from current_hand_info_table and functions
            {n=G.UIT.C, config={id="hand_card_container", align = "tm", minw=10.3, minh=8, r = 0.1, emboss = 0.04}, nodes={ -- hand cards (jokers, played, held)
              {n=G.UIT.R, config={align = "cm", minw=10.3, minh=G.CARD_H*CARD_SCALE + 0.2}, nodes={ -- jokers
                {n=G.UIT.O, config={object=Jokergram.run_history_jokers}}
              }},
              {n=G.UIT.R, config={align = "cm", minw=10.3, minh=G.CARD_H*CARD_SCALE + 0.2}, nodes={ -- played cards
                {n=G.UIT.O, config={object=Jokergram.run_history_played}}
              }},
              {n=G.UIT.R, config={align = "cm", minw=10.3, minh=G.CARD_H*CARD_SCALE + 0.2}, nodes={ -- held cards
                {n=G.UIT.O, config={object=Jokergram.run_history_held}}
              }}
            }}
          }}
        }}
      }
    },
    config = {align="tli", offset = {x=-0.2,y=-13}, major = G.ROOM_ATTACH, bond = 'Weak'}
  }

  G.FUNCS.create_run_list_page{cycle_config = {current_option = 1}}
end

Jokergram.create_hand_pager_text = function(parameter, minw)
  return {n=G.UIT.C, config={cozy_parameter = parameter, align = "cm", minw = minw}, nodes={
    {n=G.UIT.O, config={object = DynaText({string = {{ref_table = paging_table, ref_value = parameter}}, colours = {G.C.ORANGE}, shadow = true, float = true, scale = PAGER_TEXT_SIZE*0.9})}}
  }}
end

Jokergram.create_hand_pager_button = function(parameter, text)
  return {n=G.UIT.C, config={cozy_parameter = parameter, align = "cm", r = 0.1, minw = PAGER_BUTTON_SIZE, hover = true, colour = PAGER_BUTTON_COLOR, shadow = true, button = 'run_hand_pager_button'}, nodes={
    {n=G.UIT.T, config={text = text, scale = PAGER_TEXT_SIZE, colour = G.C.UI.TEXT_LIGHT}}
  }}
end

G.FUNCS.run_hand_pager_button = function(e)
  local parameter = e.config.cozy_parameter
  local run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][chosen_run]
  if not run or chosen_play.ante_count == 0 then return end
  local blind_phases = Jokergram.get_blind_phases(run.antes[chosen_play.ante])
  local current_blind = blind_phases[chosen_play.blind]
  for _, type in ipairs({
    {name='ante', id_name='ante_id', count=#chosen_play.ante_names, reset=function() chosen_play.blind=1; chosen_play.hand=1 end},
    {name='blind', id_name='blind', count=#blind_phases, reset=function() chosen_play.hand=1 end},
    {name='hand', id_name='hand', count=current_blind and #current_blind.hands or 0}
  }) do
    if parameter == type.name..'_l' then
      if chosen_play[type.id_name] <= 1 then
        chosen_play[type.id_name] = type.count
      else
        chosen_play[type.id_name] = chosen_play[type.id_name] - 1
      end
      if type.reset then type.reset() end
      if type.name == 'ante' then
        chosen_play.ante = chosen_play.ante_names[chosen_play.ante_id]
      end
    elseif parameter == type.name..'_r' then
      if chosen_play[type.id_name] >= type.count then
        chosen_play[type.id_name] = 1
      else
        chosen_play[type.id_name] = chosen_play[type.id_name] + 1
      end
      if type.reset then type.reset() end
      if type.name == 'ante' then
        chosen_play.ante = chosen_play.ante_names[chosen_play.ante_id]
      end
    end
  end
  Jokergram.run_set_play()
end

G.FUNCS.update_run_hand_pager = function(e)
  e.states.visible = not not (Jokergram.get_current_history_hand()) -- if we can get it from history, we're in valid state
  if e.states.visible then
    local run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][chosen_run]
    local blind_phases = Jokergram.get_blind_phases(run.antes[chosen_play.ante])
    local current_blind = blind_phases[chosen_play.blind]
    paging_table.ante = localize('k_ante')..' '..chosen_play.ante..'/'..chosen_play.ante_max
    paging_table.blind = localize('k_run_history_blind')..' '..chosen_play.blind..'/'..#blind_phases
    paging_table.hand = localize('k_run_history_hand')..' '..chosen_play.hand..'/'.. (current_blind and #current_blind.hands or 0)
  end
end

local HAND_INFO_BOX_SCALE = 0.79

-- Scores and played hand in Balatro's blue X red style
Jokergram.get_run_hand_info_box = function()
  -- some hardcoded scales don't matter because they are set in set_current_hand_info_prop_func
  return {n=G.UIT.C, config={align = "cm", id = 'hand_text_area', func = 'update_run_hand_info_box', colour = G.C.BLACK, r = 0.1, emboss = 0.04, padding = 0.03 * HAND_INFO_BOX_SCALE, minw=4.1}, nodes={
    {n=G.UIT.R, config={align = "cm", minh = 1.1 * HAND_INFO_BOX_SCALE}, nodes={
      {n=G.UIT.O, config={id = 'score_text', object = DynaText({string = {{ref_table = current_hand_info_table, ref_value = "score_text"}}, colours = {G.C.UI.TEXT_LIGHT}, shadow = true, float = true, scale = 0.9})}},
    }},
    {n=G.UIT.R, config={align = "cm", minh = 1.1 * HAND_INFO_BOX_SCALE}, nodes={
      {n=G.UIT.O, config={id = 'hand_name', object = DynaText({string = {{ref_table = current_hand_info_table, ref_value = "hand_name"}}, colours = {G.C.UI.TEXT_LIGHT}, shadow = true, float = true, scale = 0.6})}},
      {n=G.UIT.T, config={ref_table = current_hand_info_table, ref_value='hand_level', scale = 0.4 * HAND_INFO_BOX_SCALE, colour = G.C.UI.TEXT_LIGHT, id = 'hand_level', shadow = true}}
    }},
    {n=G.UIT.R, config={align = "cm", minh = 1 * HAND_INFO_BOX_SCALE, padding = 0.1 * HAND_INFO_BOX_SCALE}, nodes={
      {n=G.UIT.C, config={align = "cr", minw = 2 * HAND_INFO_BOX_SCALE, minh = 1 * HAND_INFO_BOX_SCALE, r = 0.1, colour = G.C.UI_CHIPS, id = 'hand_chip_area', emboss = 0.05 * HAND_INFO_BOX_SCALE}, nodes={
          {n=G.UIT.O, config={id = 'chip_text', object = DynaText({string = {{ref_table = current_hand_info_table, ref_value = "chip_text"}}, colours = {G.C.UI.TEXT_LIGHT}, font = G.LANGUAGES['en-us'].font, shadow = true, float = true, scale = 0.9})}},
          {n=G.UIT.B, config={w = 0.1 * HAND_INFO_BOX_SCALE, h = 0.1 * HAND_INFO_BOX_SCALE}},
      }},
      {n=G.UIT.C, config={align = "cm"}, nodes={
        {n=G.UIT.T, config={text = "X", lang = G.LANGUAGES['en-us'], scale = 0.8 * HAND_INFO_BOX_SCALE, colour = G.C.UI_MULT, shadow = true}},
      }},
      {n=G.UIT.C, config={align = "cl", minw = 2 * HAND_INFO_BOX_SCALE, minh = 1 * HAND_INFO_BOX_SCALE, r = 0.1, colour = G.C.UI_MULT, id = 'hand_mult_area', emboss = 0.05 * HAND_INFO_BOX_SCALE}, nodes={
        {n=G.UIT.B, config={w = 0.1 * HAND_INFO_BOX_SCALE, h = 0.1 * HAND_INFO_BOX_SCALE}},
        {n=G.UIT.O, config={id = 'mult_text', object = DynaText({string = {{ref_table = current_hand_info_table, ref_value = "mult_text"}}, colours = {G.C.UI.TEXT_LIGHT}, font = G.LANGUAGES['en-us'].font, shadow = true, float = true, scale = 0.9})}},
      }}
    }}
  }}
end

G.FUNCS.update_run_hand_info_box = function(e)
  e.states.visible = current_hand_info_table.active and true or false
end

Jokergram.set_current_hand_info_prop_func = function(id, text, callback) -- helper
  local uie = Jokergram.run_history:get_UIE_by_ID(id)
  current_hand_info_table[id] = text
  callback(uie.config, text)
  if uie.config.object then uie.config.object:update_text() end
end

-- Sets localized text and scales/color
Jokergram.set_current_hand_info = function(hand)
  -- hand level coloring
  Jokergram.set_current_hand_info_prop_func('hand_level',
    ' '..localize('k_lvl')..tostring(hand.score.lvl or '?'),
    function(config)
      config.colour = G.C.HAND_LEVELS[type(hand.score.lvl) == 'number' and math.min(hand.score.lvl, 7) or 1]
  end)
  -- hand name size
  Jokergram.set_current_hand_info_prop_func('hand_name',
    localize(hand.score.hand, 'poker_hands'),
    function(config, localized_hand)
      if localized_hand:len() >= 13 then
        config.object.scale = 12*0.56/localized_hand:len() * HAND_INFO_BOX_SCALE
      else
        config.object.scale = 2.4/math.sqrt(localized_hand:len()+5) * HAND_INFO_BOX_SCALE
      end
  end)
  -- the scores can have different parameters but logic is identical
  for _, v in ipairs({
    {id='chip_text', field='chip', scale=0.9, max=1000},
    {id='mult_text', field='mult', scale=0.9, max=1000},
    {id='score_text', field='score', scale=0.95, max=100000000},
  }) do
    Jokergram.set_current_hand_info_prop_func(v.id,
      number_format(hand.score[v.field]),
      function(config)
        config.object.scale = scale_number(hand.score[v.field], v.scale * HAND_INFO_BOX_SCALE, v.max)
    end)
  end
end

local last_list_page_input = nil
G.FUNCS.create_run_list_page = function(args)
  if not args or not args.cycle_config then return end
  last_list_page_input = args
  local page = args.cycle_config.current_option - 1
  Jokergram.emplace_ui_object('run_list_page', function(list_page)
    local run_rows = {}
    if Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[G.SETTINGS.profile] then
      for i = 0, RUNS_PER_PAGE - 1 do
        local run_i = run_count - i - page * RUNS_PER_PAGE
        if run_i >= 1 and Jokergram.RUN_HISTORY[G.SETTINGS.profile][run_i] then
          local run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][run_i]
          table.insert(run_rows, {n=G.UIT.R, config={align = "cm", padding=0.1}, nodes={
            UIBox_button({id = run_i, col = true, label = {run.name}, button = 'run_list_choose',
              colour = G.C.BLUE, minw = 4, scale = 0.4, minh = 0.65})
          }})
        end
      end
    end
    list_page.config.object = UIBox{
      definition = {n=G.UIT.ROOT, config={colour=G.C.CLEAR}, nodes={
        {n=G.UIT.C, config={align = "tm"}, nodes=run_rows}}
      },
      config = {offset = {x=0,y=0}, align = 'cm', parent = list_page}
    }
    list_page.UIBox:recalculate()
  end, Jokergram.run_history)
end

-- SET CHOSEN RUN
G.FUNCS.run_list_choose = function(e)
  if Jokergram.run_history and Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[G.SETTINGS.profile] and Jokergram.RUN_HISTORY[G.SETTINGS.profile][e.config.id] then
    chosen_run = e.config.id
    local run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][chosen_run]
    chosen_play.ante_names = Jokergram.table_keys(run.antes)
    chosen_play.ante_max = chosen_play.ante_names[#chosen_play.ante_names] or 1
    chosen_play.ante = chosen_play.ante_names[1] or 1
    chosen_play.ante_id = 1; chosen_play.blind = 1; chosen_play.hand = 1
    -- run header
    Jokergram.emplace_ui_object('run_header', function(header)
      header.config.object = UIBox{
        definition = {n=G.UIT.ROOT, config={id="run_header_def_root", colour=G.C.CLEAR, align = "tm", margin=0.1}, nodes={
          {n=G.UIT.R, config={align = "tm", padding=0.1}, nodes={
            {n=G.UIT.C, config={align = "cm"}, nodes={
              Jokergram.create_text_input{ref_table = run, ref_value = 'name', minw=3, colour = G.C.BLUE, text_scale = 0.45, callback = function()
                G.FUNCS.create_run_list_page(last_list_page_input)
                Jokergram.save_run_history(G.SETTINGS.profile)
              end}
            }},
            {n=G.UIT.C, config={minw=0.2}},
            {n=G.UIT.C, config={align = "cm", r=0.1, colour=mix_colours(G.C.CLEAR, G.C.BLACK, 0.6), padding=0.1}, nodes={
              {n=G.UIT.T, config={text = localize('k_seed')..': '..run.seed, colour = G.C.WHITE, scale = 0.45}}
            }},
            {n=G.UIT.C, config={minw=0.2}},
            {n=G.UIT.C, config={align = "cm", r=0.1, colour=mix_colours(G.C.CLEAR, G.C.BLACK, 0.6), padding=0.1}, nodes={
              {n=G.UIT.T, config={text = localize('k_best_hand')..': '..number_format(run.high_score), colour = G.C.WHITE, scale = 0.45, no_recalc = true}}
            }}
          }}
        }},
        config = {offset = {x=0,y=0}, align = 'cm', parent = header}
      }
      header.UIBox:recalculate()
    end, Jokergram.run_history)
    Jokergram.run_set_play()
  else
    chosen_run = nil
  end
end

-- Called when choosing run or switching paging (ante/blind/hand)
Jokergram.run_set_play = function()
  -- load scores
  local hand = Jokergram.get_current_history_hand()
  current_hand_info_table.active = not not hand
  if hand then
    Jokergram.run_history:get_UIE_by_ID('hand_card_container').config.colour = G.C.BLACK
    Jokergram.set_current_hand_info(hand)
  end
  -- load played cards - we do this with delay as realignment of hand info interferes with animation
  G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.06, blocking = false, blockable = false, no_delete = true,
    func = (function()
      Jokergram.run_set_played_cards(); return true
    end)
  }))
end

Jokergram.run_set_played_cards = function()
  if Jokergram.run_history_jokers and Jokergram.run_history_played and Jokergram.run_history_held then
    for i = #Jokergram.run_history_jokers.cards, 1, -1 do -- clear previous
      Jokergram.run_history_jokers:remove_card(Jokergram.run_history_jokers.cards[i]):remove()
    end
    for i = #Jokergram.run_history_played.cards, 1, -1 do -- clear previous
      Jokergram.run_history_played:remove_card(Jokergram.run_history_played.cards[i]):remove()
    end
    for i = #Jokergram.run_history_held.cards, 1, -1 do -- clear previous
      Jokergram.run_history_held:remove_card(Jokergram.run_history_held.cards[i]):remove()
    end
    local hand = Jokergram.get_current_history_hand()
    if hand then
      local jokers = hand.jokers or {}
      local played = hand.played or {}
      local held = hand.held or {}
      for k, v in ipairs(jokers) do
        if G.P_CENTERS[v.k] then -- don't crash on uninstalled jokers
          local card = Card(
            Jokergram.run_history_jokers.T.x + Jokergram.run_history_jokers.T.w/2,
            Jokergram.run_history_jokers.T.y,
            G.CARD_W*CARD_SCALE, G.CARD_H*CARD_SCALE, nil, G.P_CENTERS[v.k],
            {bypass_discovery_center = true, bypass_discovery_ui = true, bypass_lock=true})
          if v.e then card:set_edition({[v.e] = true}, true, true) end
          Jokergram.assign_ability(card.ability, v.a, 3)
          Jokergram.run_history_jokers:emplace(card)
        end
      end
      for k, v in ipairs(played) do
        Jokergram.run_history_played:emplace(Jokergram.create_history_playing_card(v, Jokergram.run_history_played))
      end
      for k, v in ipairs(held) do
        Jokergram.run_history_held:emplace(Jokergram.create_history_playing_card(v, Jokergram.run_history_held))
      end
    end
  end
end

Jokergram.create_history_playing_card = function(entry, cardarea)
  local center = entry.m and G.P_CENTERS[entry.m] or G.P_CENTERS.c_base
  local card = Card(
    cardarea.T.x + cardarea.T.w/2,
    cardarea.T.y,
    G.CARD_W*CARD_SCALE, G.CARD_H*CARD_SCALE, G.P_CARDS[entry.f], center,
    {bypass_discovery_center = true, bypass_discovery_ui = true, bypass_lock=true})
  if entry.e then card:set_edition({[entry.e] = true}, true, true) end
  if entry.s then card:set_seal(entry.s, true) end
  if entry.d then card.debuff = true end
  Jokergram.assign_ability(card.ability, entry.a, 3)
  return card
end

Jokergram.assign_ability = function(target, ability, depth)
  if ability then
    for ability_k, ability_v in pairs(ability) do
      if type(ability_v) == 'table' and depth and depth > 0 then
        if type(target[ability_k]) ~= 'table' then target[ability_k] = {} end
        Jokergram.assign_ability(target[ability_k], ability_v, depth - 1)
      elseif ability_v == '_-' then
        target[ability_k] = nil
      else
        target[ability_k] = copy_table(ability_v)
      end
    end
  end
end

Jokergram.get_current_history_hand = function()
  if not (Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[G.SETTINGS.profile] and Jokergram.RUN_HISTORY[G.SETTINGS.profile][chosen_run]) then
    return nil
  end

  local run = Jokergram.RUN_HISTORY[G.SETTINGS.profile][chosen_run]
  local blind_phase = Jokergram.get_blind_phase_by_index(run, chosen_play.ante, chosen_play.blind)

  if blind_phase and blind_phase.hands and blind_phase.hands[chosen_play.hand] then
    return blind_phase.hands[chosen_play.hand]
  end

  return nil
end