print("|----------------------|");
print("|    MothOS Loading    |");
print("|    vertion: 0.0.1    |");
print("| Author: RandomMoth64 |");
sleep(0.5);
print("|    loading kernal    |");
sleep(0.5);
print("|    MothOS loaded     |");
print("|    kernal loaded     |");
print("|    booting kernal    |");
print("|----------------------|");

local Kernal = dofile("system/kernel.lua")
Kernal.boot();
