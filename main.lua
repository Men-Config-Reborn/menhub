-- obfed by using chatgpt

local function N(s,k)
    local n = 0
    for i = 1,#s do
        n = n*10 + (tonumber(s:sub(i,i))-k-i*3)%10
    end
    return n
end

local function D(h)
    local t = {}
    for i = 1,#h,2 do
        local p = #t+1
        local b = tonumber(h:sub(i,i+1),16)
        t[p] = string.char((b-91-p*13)%256)
    end
    return table.concat(t)
end

-- Encoded constant pool
local C = {
    svc       = D("B0E9F6FFEF0E283939404F"),
    sdk       = D("D0E9F6FF0FE3E5F23A4B5560693F819AA574C5C3D7A8F2FC021F1B394D0F5A7069"),
    service   = D("D5DAF0F7110B"),
    identifier= D("99A5B4C7D1DFE7"),
    folder    = D("B5DAF0D7110B"),
    get       = D("AFBAD6"),
    dburl     = D("D0E9F6FF0FE3E5F2423E61256B7A9293ADA7C7D2D1EBE9020E211F35480F516A75446F94AA7699D2DEE3F3FED103232D4757602E797E949BB5AF89D9D9E701CA101A23334F186364798B599BA5C5BFCDD9F8F7CD162C3541"),
    game      = D("CFD6EFF4"),
    keyless   = D("D3DAFBFB011C29"),
    lua       = D("D4EAE3"),
    keyfile   = D("B5DAF0D7110BE50E3556186B7C85"),
    keyvalid  = D("B3BADBEEF2EA020C14"),
    uiurl     = D("D0E9F6FF0FE3E5F2423E61256B7A9293ADA7C7D2D1EBE9020E211F35480F516A75446F94AA7699D2DEE3F3FED103232D4757602E797E949BB5AFCFD0A3EEEF0416E42E383E1762787192"),
    title     = D("B5DAF0D7110BD63FF0284F702464979EACAABF"),
    icon      = D("DAD7FAF00F1C1B3739412426334250616C7C8B989CB0B6CAD2E1F3FB"),
    page      = D("B3DAFB"),
    section   = D("B5D6EBFD"),
    textbox   = D("B3DAFB"),
    checkbtn  = D("ABDDE7F207C9212849"),
    copykey   = D("ABE4F208BC151F313BFD506676318990B1"),
    copydiscord = D("ABE4F208BC0D1F36334C5C5B247D8799A3"),
    discord   = D("D0E9F6FF0FE3E5F234465D5A738382599FAC81A3DABDBEDD01E32F0C25"),
    space     = D("88"),
    newline   = D("72"),
    cr        = D("75"),
    empty     = D("")
}

local HttpService = game:GetService(C.svc)
local httpRequest = (syn and syn.request) or request or http_request

local Junkie = loadstring(game:HttpGet(C.sdk))()

Junkie.service = C.service
Junkie.identifier = C.identifier
Junkie.provider = C.service

local function hasFileSystemSupport()
    return type(writefile) == "function"
       and type(readfile) == "function"
       and type(isfile) == "function"
end

local function check(key)
    local result = Junkie.check_key(key)

    return result
       and result.valid
       and result.message == C.keyvalid
       or false
end

-- Virtual registers
local R = {
    [0] = {
        http = HttpService,
        request = httpRequest,
        junkie = Junkie
    },

    [12] = C.empty
}

-- VM instruction handlers
local dispatch = {}
local execute

-- FS_CHECK
dispatch[N("193",7)] = function(R,I)
    R[I[2]] = hasFileSystemSupport()
end

-- DATABASE_REQUEST
dispatch[N("42",7)] = function(R,I)
    makefolder(C.folder)

    local response = R[0].request({
        Method = C.get,
        Url = C.dburl
    })

    R[I[2]] = response.Body
end

-- DATABASE_DECODE
dispatch[N("246",7)] = function(R,I)
    R[I[2]] = R[0].http:JSONDecode(R[I[3]])
end

-- GAME_LOOKUP
dispatch[N("95",7)] = function(R,I)
    for _,entry in R[I[3]] do
        if entry[C.game] == game.GameId then
            R[I[2]] = entry
        end
    end
end

-- JUMP_IF_FALSE
dispatch[N("251",7)] = function(R,I)
    if not R[I[2]] then
        return I[3]
    end
end

-- JUMP_IF_NIL
dispatch[N("75",7)] = function(R,I)
    if R[I[2]] == nil then
        return I[3]
    end
end

-- KEYLESS_EXECUTION
dispatch[N("111",7)] = function(R,I,pc,count)
    local data = R[I[2]]

    if data[C.keyless] then
        getgenv().SCRIPT_KEY = C.empty

        loadstring(game:HttpGet(data[C.lua]))()

        return count+1
    end
end

-- SAVED_KEY_READ
dispatch[N("6",7)] = function(R,I)
    local function attempt()
        return pcall(function()
            return readfile(C.keyfile)
        end)
    end

    local ok,value = attempt()

    if not ok then
        for i = 1,N("5",7) do
            task.wait(N("28",7)/N("136",7))

            ok,value = attempt()

            if ok then
                break
            end
        end
    end

    R[I[2]] = ok
    R[I[3]] = value
end

-- SAVED_KEY_VALIDATION
dispatch[N("173",7)] = function(R,I,pc,count)
    if R[I[2]] and R[I[3]] then
        if check(R[I[3]]) then
            getgenv().SCRIPT_KEY = R[I[3]]

            loadstring(
                game:HttpGet(R[4][C.lua])
            )()

            return count+1
        else
            delfile(C.keyfile)
            R[7] = true
        end
    end
end

-- KEY SUBMISSION
dispatch[N("149",7)] = function(R)
    if check(R[12]) then
        makefolder(C.folder)
        writefile(C.keyfile,R[12])

        R[9]:delete()

        getgenv().SCRIPT_KEY = R[12]

        loadstring(
            game:HttpGet(R[4][C.lua])
        )()
    end
end

-- COPY KEY LINK
dispatch[N("236",7)] = function(R)
    local linkkey = R[0].junkie.get_key_link()

    if linkkey then
        setclipboard(linkkey)
    end
end

-- COPY DISCORD
dispatch[N("22",7)] = function()
    setclipboard(C.discord)
end

-- UI INITIALIZATION
dispatch[N("40",7)] = function(R)

    R[8] = loadstring(
        game:HttpGet(C.uiurl)
    )()

    R[9] = R[8]:new({
        name = C.title,
        icon = C.icon
    })

    R[10] = R[9]:page({
        text = C.page
    })

    R[11] = R[10]:section({
        name = C.section
    })

    R[12] = C.empty

    R[11]:textbox({
        name = C.textbox,

        callback = function(v)
            R[12] = v
                :gsub(C.space,C.empty)
                :gsub(C.newline,C.empty)
                :gsub(C.cr,C.empty)
        end
    })

    R[11]:button({
        name = C.checkbtn,

        callback = function()
            execute({
                {N("149",7)}
            },R)
        end
    })

    R[11]:button({
        name = C.copykey,

        callback = function()
            execute({
                {N("236",7)}
            },R)
        end
    })

    R[11]:button({
        name = C.copydiscord,

        callback = function()
            execute({
                {N("22",7)}
            },R)
        end
    })
end

-- VM HALT
dispatch[N("270",7)] = function(R,I,pc,count)
    return count+1
end

-- VM EXECUTOR
execute = function(code,registers)
    local pc = 1
    local count = #code
    local steps = 0

    while pc <= count do
        steps += 1

        if steps > 10000 then
            error("VM instruction limit exceeded")
        end

        local instruction = code[pc]
        local handler = dispatch[instruction[1]]

        if not handler then
            error("Invalid VM instruction")
        end

        local nextpc = handler(
            registers,
            instruction,
            pc,
            count
        )

        if nextpc ~= nil then
            pc = nextpc
        else
            pc += 1
        end
    end
end

-- ENCODED MAIN PROGRAM
local MAIN = {
    {N("193",7),1},
    {N("251",7),1,11},
    {N("42",7),2},
    {N("246",7),3,2},
    {N("95",7),4,3},
    {N("75",7),4,11},
    {N("111",7),4},
    {N("6",7),5,6},
    {N("173",7),5,6},
    {N("40",7)},
    {N("270",7)}
}

-- START VM
execute(MAIN,R)
