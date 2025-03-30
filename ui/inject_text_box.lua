CozyStats.create_text_input = function (args)
  local text_holder = {text=args.ref_table and args.ref_table[args.ref_value] or 'REF_TABLE ERROR'}
  local text_node = {n=G.UIT.T, config={
    ref_table = text_holder, ref_value = 'text', no_recalc = true,
    colour = args.text_color or G.C.WHITE, scale = args.text_scale or 0.4
  }}
  return {n=G.UIT.R,
    config={
      cozytextbox=true, -- marker for text_input_key override
      cozy_text_holder=text_holder,
      cozy_ref_table = args.ref_table, -- table to read value from and write on success
      cozy_ref_value = args.ref_value, -- key to the table
      cozy_on_change = args.callback,
      padding=args.padding or 0.1,
      mintl=args.mintl or 3,
      maxtl=args.maxtl or 16,
      align = "cl",
      minw=args.minw or 4,
      minh=args.minh or 0.5,
      r=args.r or 0.1,
      colour=args.colour or G.C.RED,
      button='cozystats_text_click',
      func='cozystats_text_box'
    },
    nodes={text_node}
  }
end

local orig_text_input_key = G.FUNCS.text_input_key
G.FUNCS.text_input_key = function(args)
  if args and args.e and args.e.config and args.e.config.cozytextbox then
    local strlen = string.len(args.e.config.current_text)
    if args.key == 'backspace' then
      if strlen > 0 then
        args.e.config.current_text = string.sub(args.e.config.current_text, 1, strlen - 1)
      end
    elseif args.key == 'return' then
      if strlen >= args.e.config.mintl and strlen <= args.e.config.maxtl then
        args.e.config.cozy_ref_table[args.e.config.cozy_ref_value] = args.e.config.current_text
        G.CONTROLLER.text_input_hook = nil
        if args.e.config.cozy_on_change then
          args.e.config.cozy_on_change(args.e.config.current_text, args.e)
        end
      end
    elseif strlen < args.e.config.maxtl then
      if args.key == 'space' then args.key = ' ' end
      if args.caps then args.key = string.upper(args.key) end
      local corpus = ' 1234567890-=;\',./!@#$%^&*()_+:"<>?ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
      local lower_ext = '1234567890-=;\',./'
      local upper_ext = '!@#$%^&*()_+:"<>?'
      if string.find(lower_ext, args.key) and args.caps then 
        args.key = string.sub(string.sub(upper_ext,string.find(lower_ext, args.key)), 0, 1)
      end
      if string.len(args.key) == 1 and string.find(corpus, args.key, 1, true) then
        args.e.config.current_text = args.e.config.current_text..args.key
      end
    end
  else
    orig_text_input_key(args)
  end
end

G.FUNCS.cozystats_text_click = function(e)
  if G.CONTROLLER.text_input_hook ~= e then
    e.config.current_text = e.config.cozy_ref_table[e.config.cozy_ref_value]
    G.CONTROLLER.text_input_hook = e
  end
end

G.FUNCS.cozystats_text_box = function(e)
  if not e.config.default_colour then e.config.default_colour = e.config.colour end
  if G.CONTROLLER.text_input_hook == e then -- if hooked, update color and current text
    if not e.config.was_hooked then
      e.config.colour = mix_colours(e.config.default_colour, HEX('1f1f26'), 0.5)
      e.config.was_hooked = true
    end
    e.config.cozy_text_holder.text = e.config.current_text..'_'
  elseif e.config.was_hooked then -- unhook, reset to default
    e.config.colour = e.config.default_colour
    e.config.cozy_text_holder.text = e.config.cozy_ref_table[e.config.cozy_ref_value]
    e.config.was_hooked = false
  end
end
