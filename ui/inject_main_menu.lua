local original_create_UIBox_main_menu_buttons = create_UIBox_main_menu_buttons
create_UIBox_main_menu_buttons = function ()
  orig = original_create_UIBox_main_menu_buttons()
  -- PLAY
  orig.nodes[1].nodes[1].nodes[1].nodes[1].nodes[1].config.minw = 2.2
  orig.nodes[1].nodes[1].nodes[1].nodes[1].nodes[1].config.maxw = 2.2
  -- OPTIONS
  orig.nodes[1].nodes[1].nodes[2].nodes[1].nodes[1].nodes[1].config.minw = 2
  orig.nodes[1].nodes[1].nodes[2].nodes[1].nodes[1].nodes[1].config.maxw = 2
  orig.nodes[1].nodes[1].nodes[2].nodes[1].nodes[1].nodes[1].nodes[1].config.scale =
    orig.nodes[1].nodes[1].nodes[2].nodes[1].nodes[1].nodes[1].nodes[1].config.scale * 0.8
  -- QUIT
  if orig.nodes[1].nodes[1].nodes[2].nodes[3] then
    orig.nodes[1].nodes[1].nodes[2].nodes[3].nodes[1].nodes[1].config.minw = 1.6
    orig.nodes[1].nodes[1].nodes[2].nodes[3].nodes[1].nodes[1].config.maxw = 1.6
    orig.nodes[1].nodes[1].nodes[2].nodes[3].nodes[1].nodes[1].nodes[1].config.scale =
      orig.nodes[1].nodes[1].nodes[2].nodes[3].nodes[1].nodes[1].nodes[1].config.scale * 0.8
  end
  -- COLLECTION
  if orig.nodes[1].nodes[1].nodes[3] then
    orig.nodes[1].nodes[1].nodes[3].nodes[1].nodes[1].config.minw = 3
    orig.nodes[1].nodes[1].nodes[3].nodes[1].nodes[1].config.maxw = 3
    orig.nodes[1].nodes[1].nodes[3].nodes[1].nodes[1].nodes[1].config.scale =
    orig.nodes[1].nodes[1].nodes[3].nodes[1].nodes[1].nodes[1].config.scale * 0.75
  end
  -- MODS
  if orig.nodes[1].nodes[1].nodes[4] then
    orig.nodes[1].nodes[1].nodes[4].nodes[1].nodes[1].config.minw = 1.6
    orig.nodes[1].nodes[1].nodes[4].nodes[1].nodes[1].config.maxw = 1.6
    orig.nodes[1].nodes[1].nodes[4].nodes[1].nodes[1].config.minh = 1.35
    orig.nodes[1].nodes[1].nodes[4].nodes[1].nodes[1].config.maxh = 1.35
  end
  table.insert(orig.nodes[1].nodes[1].nodes, 2, UIBox_button({
    id = "run_history_button",
    minh = 1.55,
    minw = 2.6,
    col = true,
    button = "slide_in_run_history",
    colour = HEX('7bcce3'),
    label = {localize('cozystats_history_cap')},
    scale = 0.45 * 1.2
  }))
  return orig
end