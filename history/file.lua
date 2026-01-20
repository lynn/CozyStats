Jokergram.save_run_history = function(profile)
    if Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[profile]
        and #Jokergram.RUN_HISTORY[profile] >= 1 and Jokergram.RUN_HISTORY[profile][1]
    then
        G.SAVE_MANAGER.channel:push({
            type = 'save_cozy_run_history',
            save_table = Jokergram.RUN_HISTORY[profile],
            profile_num = profile})
    end
end

Jokergram.reset_run_history = function(profile)
    love.filesystem.remove(profile..'/'..'cozy_run_history.jkr')
    if Jokergram.RUN_HISTORY and Jokergram.RUN_HISTORY[profile] then
        Jokergram.RUN_HISTORY[profile] = nil
    end
end

Jokergram.load_run_history = function(profile)
    if not Jokergram.RUN_HISTORY then Jokergram.RUN_HISTORY = {} end
    Jokergram.RUN_HISTORY[profile] = nil
    local info = get_compressed(profile..'/cozy_run_history.jkr') or 'return {}'
    if info ~= nil then
        local unpacked = STR_UNPACK(info)
        if type(unpacked) == 'table' and next(unpacked) then
            Jokergram.RUN_HISTORY[profile] = unpacked
        end
    end
end
