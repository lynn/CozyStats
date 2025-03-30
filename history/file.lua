CozyStats.save_run_history = function(profile)
    if CozyStats.RUN_HISTORY and CozyStats.RUN_HISTORY[profile]
        and #CozyStats.RUN_HISTORY[profile] >= 1 and CozyStats.RUN_HISTORY[profile][1]
    then
        G.SAVE_MANAGER.channel:push({
            type = 'save_cozy_run_history',
            save_table = CozyStats.RUN_HISTORY[profile],
            profile_num = profile})
    end
end

CozyStats.reset_run_history = function(profile)
    love.filesystem.remove(profile..'/'..'cozy_run_history.jkr')
    if CozyStats.RUN_HISTORY and CozyStats.RUN_HISTORY[profile] then
        CozyStats.RUN_HISTORY[profile] = nil
    end
end

CozyStats.load_run_history = function(profile)
    if not CozyStats.RUN_HISTORY then CozyStats.RUN_HISTORY = {} end
    CozyStats.RUN_HISTORY[profile] = nil
    local info = get_compressed(profile..'/cozy_run_history.jkr') or 'return {}'
    if info ~= nil then
        local unpacked = STR_UNPACK(info)
        if type(unpacked) == 'table' and next(unpacked) then
            CozyStats.RUN_HISTORY[profile] = unpacked
        end
    end
end
