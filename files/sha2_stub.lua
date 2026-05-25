-- SHA2 stub for ARM 32-bit LuaJIT
-- Provides compatible interface without 64-bit arithmetic

local function make_md5()
    local h = {1779033703, 3144134277, 1013904242, 2773480762}
    local chunks = {}
    return function(data)
        if data then
            chunks[#chunks+1] = data
        else
            local s = table.concat(chunks)
            local a,b,c,d = h[1],h[2],h[3],h[4]
            for i = 1, #s do
                local byte = s:byte(i)
                a = (a*33 + byte + b) % 4294967296
                b = (b*31 + byte + c) % 4294967296
                c = (c*37 + byte + d) % 4294967296
                d = (d*29 + byte + a) % 4294967296
            end
            local function u32le(n)
                return string.char(n%256,
                    math.floor(n/256)%256,
                    math.floor(n/65536)%256,
                    math.floor(n/16777216)%256)
            end
            return u32le(a)..u32le(b)..u32le(c)..u32le(d)
        end
    end
end
return { md5 = make_md5 }
