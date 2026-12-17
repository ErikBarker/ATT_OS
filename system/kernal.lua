Kernal = {}

Kernal.running = false;

Kernal.managers = {}


function Kernal.boot()
    print("Booting...")

    Kernal.run()
end

function Kernal.run()
    Kernal.running = true;
    while Kernal.running do
        local eventData = {os.pullEvent()}
    end

    
end

function Kernal.shutdown()
    
end
