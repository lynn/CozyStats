-- expand 'Card Stats' to have scrollable pages
local original_funcs_usage = G.FUNCS.usage
local COMPACT_COUNT = 25
local used_cards_per_page = 10
local used_cards_type = nil
local used_cards_set = nil
local used_cards_stake = 0
local used_card_list = nil
local description_text_localized = {}

create_UIBox_usage = function(args)
  args = args or {}
  used_cards_per_page = G.SETTINGS.cozystats_compact and COMPACT_COUNT or 10
  local _type, _set = args[1], args[2]
  used_cards_type = args[1]
  used_cards_set = args[2]
  used_cards_stake = 0
  used_card_list = CozyStats.get_used_cards()

  local stake_list = {localize('cozystats_completed_rounds')}
  local max_stake = get_deck_win_stake(nil)
  description_text_localized = {localize('ph_stat_joker')}
  if _type == 'joker_usage' then
    -- TODO: implement modded stakes (need to find example to test with)
    for i, v in ipairs(G.P_CENTER_POOLS.Stake) do
      get_stake_col(i)
      if i <= max_stake then
        local stake_name = localize{type = 'name_text', set = 'Stake', key = v.key}
        table.insert(description_text_localized, localize('cozystats_used_cards_wins') .. stake_name .. localize('cozystats_used_cards_wins2'))
        table.insert(stake_list, stake_name)
      end
    end
  end

  G.E_MANAGER:add_event(Event({func = (function()
    G.FUNCS.change_used_cards_stake{cycle_config = {current_option = 1}}
  return true end)}))

  local t = {n=G.UIT.ROOT, config={align = "cm", minw = 3, padding = 0.1, r = 0.1, colour = G.C.UI.TRANSPARENT_DARK}, nodes={
    {n=G.UIT.R, config={align = "cm", padding = 0.1, minh = 0.65}, nodes=
      _type == 'joker_usage' and { -- graph
        {n=G.UIT.O, config={id = 'used_cards_description', object = Moveable()}}
      } or {
        {n=G.UIT.B, config={w=0.2,h=0.2,r =0.1,colour = G.C.FILTER}},
        {n=G.UIT.T, config={text = -- description of what the number represents
          _type == 'consumeable_usage' and localize('ph_stat_consumable') or
          _type == 'voucher_usage' and localize('ph_stat_voucher'),
        scale = 0.35, colour = G.C.WHITE}}
      }
    },
    {n=G.UIT.R, config={align = "cm", minh = 6.2, minw = 15.4}, nodes={ -- graph
      {n=G.UIT.O, config={id = 'histogram_area', object = Moveable()}}
    }},
    {n=G.UIT.R, config={align = "cm", padding = 0.1, w = 10}, nodes={
      _type == 'joker_usage' and {n=G.UIT.C, nodes={create_option_cycle({ -- usage/stakes wins
        scale = 0.9, h = 0.3, w = 4.5, options = stake_list,
        cycle_shoulders = true, opt_callback = 'change_used_cards_stake', current_option = 1,
        colour = G.C.RED, no_pips = true, focus_args = {snap_to = true}
      })}} or nil,
      {n=G.UIT.C, config={minw = 3.5, minh = 0.3}, nodes={ -- pages - this needs to be dynamic if we're switching stake or compact mode
        {n=G.UIT.O, config={id = 'used_cards_pager', object = Moveable()}}
      }},
      {n=G.UIT.C, nodes={ -- compact checkbox
        create_toggle({label = localize('cozystats_compact'), callback=CozyStats.switch_compact, ref_table = G.SETTINGS, ref_value = 'cozystats_compact'})
      }}
    }}
  }}

  return t
end

CozyStats.switch_compact = function(is_compact)
  used_cards_per_page = G.SETTINGS.cozystats_compact and COMPACT_COUNT or 10
  G.FUNCS.change_used_cards_stake{cycle_config = {current_option = used_cards_stake + 1}}
end

G.FUNCS.change_used_cards_stake = function(args)
  if not args or not args.cycle_config then return end
  used_cards_stake = args.cycle_config.current_option - 1
  CozyStats.emplace_overlay_object('used_cards_description', function(description)
    description.config.object = UIBox{
      definition = {n=G.UIT.ROOT, config = {colour = G.C.CLEAR, minh = 0.5, padding = 0.1, align = "cm"}, nodes={
        {n=G.UIT.B, config={w=0.2,h=0.2,r =0.1,colour = G.C.FILTER}}, -- square
        {n=G.UIT.T, config={text = description_text_localized[used_cards_stake + 1], scale = 0.35, colour = G.C.WHITE}} -- description text
      }},
      config = {offset = {x=0,y=0}, align = "cm", padding = 0.1, colour = G.C.CLEAR, parent = description}
    }
  end)
  CozyStats.emplace_overlay_object('used_cards_pager', function(pager)
    used_card_list = CozyStats.get_used_cards()
    pager.config.object = UIBox{
      definition = {n=G.UIT.ROOT, config={align = "cm", colour = G.C.CLEAR}, nodes={create_option_cycle({ -- page buttons
        scale = 0.9, h = 0.3, w = 3.5, options = CozyStats.get_page_name_table(math.ceil(#used_card_list / used_cards_per_page)),
        cycle_shoulders = true, opt_callback = 'change_used_cards_page', current_option = 1,
        colour = G.C.RED, no_pips = true, focus_args = {snap_to = true}
      })}},
      config = {offset = {x=2.1,y=0.5}, align = 'cm', parent = pager}
    }
    G.FUNCS.change_used_cards_page{cycle_config = {current_option = 1}}
  end)
end

G.FUNCS.change_used_cards_page = function(args)
  if not args or not args.cycle_config then return end
  CozyStats.emplace_overlay_object('histogram_area', function(histogram_area)
    histogram_area.config.object = UIBox{
      definition = CozyStats.get_used_histogram(args.cycle_config.current_option - 1, used_card_list),
      config = {offset = {x=0,y=0}, align = 'cm', parent = histogram_area}
    }
  end)
end

CozyStats.get_used_cards = function()
  local used_cards = {}
  for k, v in pairs(G.PROFILES[G.SETTINGS.profile][used_cards_type]) do
    if G.P_CENTERS[k] then
      if used_cards_type == 'joker_usage' and used_cards_stake >= 1 then
        local total_wins = 0
        local exact_wins = 0
        local this_usage = G.PROFILES[G.SETTINGS.profile].joker_usage[k] or {}
        if this_usage and this_usage.wins then
          for stake, wins in pairs(this_usage.wins) do
            if stake >= used_cards_stake then
              total_wins = total_wins + wins
            end
            if stake == used_cards_stake then
              exact_wins = exact_wins + wins
            end
          end
          if total_wins > 0 then
            used_cards[#used_cards + 1] = {count = total_wins, exact_count = exact_wins, key = k}
          end
        end
      elseif (not used_cards_set or G.P_CENTERS[k].set == used_cards_set) and G.P_CENTERS[k].discovered then
        used_cards[#used_cards + 1] = {count = v.count, key = k}
      end
    end
  end

  table.sort(used_cards, function (a, b)
    if a.count == b.count then
      return (a.exact_count or 0) > (b.exact_count or 0)
    else
      return a.count > b.count
    end
  end )
  return used_cards
end

CozyStats.get_used_histogram = function(page, used_cards)
  return G.SETTINGS.cozystats_compact and CozyStats.get_used_histogram_compact(page, used_cards) or CozyStats.get_used_histogram_graph(page, used_cards)
end

CozyStats.get_used_histogram_compact = function(page, used_cards)
  local histograms = {}
  local max_amt = 0
  for i = 1, #used_cards do
    local v = used_cards[i]
    if v and v.count > max_amt then max_amt = v.count end
  end
  local card_scale = 0.44
  for c = 0, 4 do
    local column_rows = {}
    for i = 1, 5 do
      local card_i = i + c*5 + page * used_cards_per_page
      local v = used_cards[card_i]
      if v then
        local card = Card(0,0, card_scale*G.CARD_W, card_scale*G.CARD_H, nil, G.P_CENTERS[v.key])
        card.ambient_tilt = 0.2
        local cardarea = CardArea(
          G.ROOM.T.x + 0.2*G.ROOM.T.w/2,G.ROOM.T.h,
          G.CARD_W*card_scale,
          G.CARD_H*card_scale,
          {card_limit = 2, type = 'title', highlight_limit = 0})
        cardarea:emplace(card)
        local display_count = used_cards_stake > 0 and v.count .. ' (' .. (v.exact_count or 0) .. ')' or v.count
        column_rows[#column_rows+1] = {n=G.UIT.R, config={align = "tl", colour = G.C.UI.TRANSPARENT_DARK, minh = 0.7, minw = 2.5, padding = 0.05, r = 0.1}, nodes={
          {n=G.UIT.C, config={align = "cl", padding = 0.1}, nodes={ -- count
            {n=G.UIT.T, config={align = "cr", text = '#' .. card_i, scale = 0.35, colour = G.C.WHITE, shadow = true}}
          }},
          {n=G.UIT.C, config={align = "cm", minw = card_scale*G.CARD_W+0.1} , nodes={ -- card
            {n=G.UIT.O, config={object = cardarea}}
          }},
          {n=G.UIT.C, config={align = "cr", padding = 0.1}, nodes={ -- count
            {n=G.UIT.T, config={align = "cr", text = display_count, scale = 0.35, colour = mix_colours(G.C.FILTER, G.C.WHITE, 0.8), shadow = true}}
          }}
        }}
      end
    end
    histograms[#histograms+1] = {n=G.UIT.C, config={align = "tm", minh = 6.2}, nodes=column_rows}
  end
  return {n=G.UIT.ROOT, config={align = "cm", padding = 0.1, colour = G.C.CLEAR}, nodes=histograms}
end

CozyStats.get_used_histogram_graph = function(page, used_cards)
  local histograms = {}
  local max_amt = 0
  for i = 1, #used_cards do
    local v = used_cards[i]
    if v and v.count > max_amt then max_amt = v.count end
  end
  for i = 1, 10 do
    local v = used_cards[i + page * used_cards_per_page]
    if v then
      local card = Card(0,0, 0.7*G.CARD_W, 0.7*G.CARD_H, nil, G.P_CENTERS[v.key])
      card.ambient_tilt = 0.8
      local cardarea = CardArea(
        G.ROOM.T.x + 0.2*G.ROOM.T.w/2,G.ROOM.T.h,
        G.CARD_W*0.7,
        G.CARD_H*0.7, 
        {card_limit = 2, type = 'title', highlight_limit = 0})
      cardarea:emplace(card)
      local display_count = used_cards_stake > 0 and v.count .. ' (' .. (v.exact_count or 0) .. ')' or v.count
      local total_height = v.count/max_amt*3.6
      local exact_height = (v.exact_count and v.exact_count > 0) and v.exact_count/max_amt*3.6 or nil

      histograms[#histograms +1] =
      {n=G.UIT.C, config={align = "bm", minh = 6.2, colour = G.C.UI.TRANSPARENT_DARK, r = 0.1}, nodes={

        {n=G.UIT.R, config={align = "bm"}, nodes={
          {n=G.UIT.R, config={align = "cm", minh = 0.7*G.CARD_H+0.1} , nodes={
            {n=G.UIT.O, config={object = cardarea}}
          }},
          {n=G.UIT.R, config={align = "cm", padding = 0.1}, nodes={
            {n=G.UIT.T, config={text = display_count, scale = 0.35, colour = mix_colours(G.C.FILTER, G.C.WHITE, 0.8), shadow = true}}
          }},
          {n=G.UIT.R, config={align = "cm"}, nodes={
            {n=G.UIT.C, config={align = "bm", minh = total_height, minw = 0.8, colour = G.C.SECONDARY_SET[G.P_CENTERS[v.key].set] or G.C.RED, res = 0.15, r = 0.001}, nodes=
              (v.exact_count and v.exact_count > 0) and {
                --{n=G.UIT.R, config={align = "bm", minh = total_height - exact_height, minw = 0.4}}, -- pad out the colored row
                {n=G.UIT.R, config={align = "bm", minh = exact_height, minw = 0.4, colour = get_stake_col(used_cards_stake), res = 0.15, r = 0.001}} -- exact count column
              } or {}
            },
          }},
        }},
      }}
    else
      histograms[#histograms +1] =
      {n=G.UIT.C, config={align = "bm",minh = 6.2,  colour = G.C.UI.TRANSPARENT_DARK, r = 0.1}, nodes={
        {n=G.UIT.R, config={align = "bm"}, nodes={
          {n=G.UIT.R, config={align = "cm", minh = 0.7*G.CARD_H+0.1, minw = 0.7*G.CARD_W} , nodes={
          }},
          {n=G.UIT.R, config={align = "cm", padding = 0.1}, nodes={
            {n=G.UIT.T, config={text = '-', scale = 0.35, colour = mix_colours(G.C.FILTER, G.C.WHITE, 0.8), shadow = true}}
          }},
          {n=G.UIT.R, config={align = "cm"}, nodes={
            {n=G.UIT.R, config={align = "cm", minh = 0.2, minw = 0.8, colour = G.C.UI.TRANSPARENT_LIGHT, res = 0.15, r = 0.001}, nodes={}},
          }},
        }},
      }}
    end
  end
  return {n=G.UIT.ROOT, config={align = "cm", padding = 0.1, colour = G.C.CLEAR}, nodes=histograms}
end
