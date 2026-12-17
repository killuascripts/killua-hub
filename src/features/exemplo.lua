return function(ctx)
    local tab = ctx.win:addTab("exemplo")
    tab:section("demonstração")
    tab:toggle("loop de teste", false, function(on)
        if on then
            task.spawn(function()
                while on do
                    print("[killua] tick", os.clock())
                    task.wait(1)
                end
            end)
        end
    end)
end
