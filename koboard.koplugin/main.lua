local WidgetContainer = require("ui/widget/container/widgetcontainer")
local Dispatcher = require("dispatcher")
local logger = require("logger")
local _ = require("gettext")

local KOBoard = WidgetContainer:extend{
    name = "koboard",
    is_doc_only = false,
}

local SETTINGS_KEY_ENABLED = "koboard_enabled"
local SETTINGS_KEY_CHECK_UPDATES = "koboard_check_updates"

local DEX_B64 = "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YW5kcm9pZC92aWV3L1dpbmRvdzsAHExhbmRyb2lkL3ZpZXcvV2luZG93TWFuYWdlcjsALkxhbmRyb2lkL3ZpZXcvaW5wdXRtZXRob2QvQmFzZUlucHV0Q29ubmVjdGlvbjsAJUxhbmRyb2lkL3ZpZXcvaW5wdXRtZXRob2QvRWRpdG9ySW5mbzsAKExhbmRyb2lkL3ZpZXcvaW5wdXRtZXRob2QvRXh0cmFjdGVkVGV4dDsAL0xhbmRyb2lkL3ZpZXcvaW5wdXRtZXRob2QvRXh0cmFjdGVkVGV4dFJlcXVlc3Q7ACpMYW5kcm9pZC92aWV3L2lucHV0bWV0aG9kL0lucHV0Q29ubmVjdGlvbjsALUxhbmRyb2lkL3ZpZXcvaW5wdXRtZXRob2QvSW5wdXRNZXRob2RNYW5hZ2VyOwApTGFuZHJvaWQvd2lkZ2V0L0ZyYW1lTGF5b3V0JExheW91dFBhcmFtczsAI0xkYWx2aWsvYW5ub3RhdGlvbi9FbmNsb3NpbmdNZXRob2Q7AB5MZGFsdmlrL2Fubm90YXRpb24vSW5uZXJDbGFzczsAJExkYWx2aWsvYW5ub3RhdGlvbi9NZXRob2RQYXJhbWV0ZXJzOwAdTGRhbHZpay9hbm5vdGF0aW9uL1NpZ25hdHVyZTsADkxqYXZhL2lvL0ZpbGU7ABRMamF2YS9pby9GaWxlV3JpdGVyOwAVTGphdmEvaW8vSU9FeGNlcHRpb247ABhMamF2YS9sYW5nL0NoYXJTZXF1ZW5jZTsAFUxqYXZhL2xhbmcvQ2hhcmFjdGVyOwATTGphdmEvbGFuZy9JbnRlZ2VyOwAQTGphdmEvbGFuZy9NYXRoOwASTGphdmEvbGFuZy9PYmplY3Q7ABRMamF2YS9sYW5nL1J1bm5hYmxlOwASTGphdmEvbGFuZy9TdHJpbmc7ABlMamF2YS9sYW5nL1N0cmluZ0J1aWxkZXI7ABpMamF2YS9uaW8vY2hhcnNldC9DaGFyc2V0OwAjTGphdmEvbmlvL2NoYXJzZXQvU3RhbmRhcmRDaGFyc2V0czsAIExvcmcva29yZWFkZXIva29ib2FyZC9LT0JvYXJkSUM7ACRMb3JnL2tvcmVhZGVyL2tvYm9hcmQvS09Cb2FyZFNob3ckMTsAJExvcmcva29yZWFkZXIva29ib2FyZC9LT0JvYXJkU2hvdyQyOwAkTG9yZy9rb3JlYWRlci9rb2JvYXJkL0tPQm9hcmRTaG93JDM7ACJMb3JnL2tvcmVhZGVyL2tvYm9hcmQvS09Cb2FyZFNob3c7ACJMb3JnL2tvcmVhZGVyL2tvYm9hcmQvS09Cb2FyZFZpZXc7AANTVDoABVVURl84AAFWAAJWSQADVklJAAJWTAADVkxJAARWTElJAAZWTElJSUkAA1ZMTAAHVkxMTExJSQADVkxaAAJWWgABWgACWkkAA1pJSQACWkwAA1pMSQACW0IAAltDAAphY2Nlc3MkMDAwAAphY2Nlc3MkMTAwAAphY2Nlc3MkMjAwAAthY2Nlc3NGbGFncwAKYWN0aW9uRmlsZQAOYWN0aW9uVGVtcEZpbGUABmFjdGl2ZQAIYWN0aXZpdHkADmFkZENvbnRlbnRWaWV3ABlhZGRPbkdsb2JhbExheW91dExpc3RlbmVyAAZhcHBlbmQABmJvdHRvbQAKY2xlYXJGb2N1cwAFY2xvc2UACmNvbW1pdFRleHQABmRlbGV0ZQAVZGVsZXRlU3Vycm91bmRpbmdUZXh0ACFkZWxldGVTdXJyb3VuZGluZ1RleHRJbkNvZGVQb2ludHMACmVkaXRvclRleHQACWVtaXRTdGF0ZQAOZW5jb2RlVG9TdHJpbmcAC2V4dEZpbGVzRGlyABNmaW5pc2hDb21wb3NpbmdUZXh0AAlnZXRBY3Rpb24ACGdldEJ5dGVzAAtnZXRDYXBzTW9kZQANZ2V0Q2hhcmFjdGVycwAKZ2V0Q29udGV4dAARZ2V0Q3Vyc29yQ2Fwc01vZGUADGdldERlY29yVmlldwARZ2V0RGVmYXVsdERpc3BsYXkAC2dldEVkaXRhYmxlABBnZXRFeHRyYWN0ZWRUZXh0AApnZXRLZXlDb2RlAAxnZXRNZXRhU3RhdGUAC2dldFJlYWxTaXplAA5nZXRSZXBlYXRDb3VudAAPZ2V0U2VsZWN0ZWRUZXh0AA9nZXRTZWxlY3Rpb25FbmQAEWdldFNlbGVjdGlvblN0YXJ0ABBnZXRTeXN0ZW1TZXJ2aWNlABJnZXRUZXh0QWZ0ZXJDdXJzb3IAE2dldFRleHRCZWZvcmVDdXJzb3IADmdldFVuaWNvZGVDaGFyABNnZXRWaWV3VHJlZU9ic2VydmVyAAlnZXRXaW5kb3cAEGdldFdpbmRvd01hbmFnZXIAHGdldFdpbmRvd1Zpc2libGVEaXNwbGF5RnJhbWUABGhpZGUACmltZU9wdGlvbnMAA2ltbQAPaW5pdGlhbENhcHNNb2RlAA1pbml0aWFsU2VsRW5kAA9pbml0aWFsU2VsU3RhcnQAD2lucHV0Q29ubmVjdGlvbgAJaW5wdXRUeXBlAAxpbnB1dF9tZXRob2QAHWluc3RhbGxLZXlib2FyZEhlaWdodExpc3RlbmVyAAdpc0VtcHR5AAxpc0lTT0NvbnRyb2wADmtvYm9hcmRfaGVpZ2h0ABJrb2JvYXJkX2hlaWdodC50bXAADWtvYm9hcmRfaW5wdXQAEWtvYm9hcmRfaW5wdXQudG1wAApsYXN0SGVpZ2h0AA5sYXlvdXRMaXN0ZW5lcgAKbGVmdE1hcmdpbgAGbGVuZ3RoAANtYXgAA21pbgAEbmFtZQAFbmFtZXMAE29uQ2hlY2tJc1RleHRFZGl0b3IAF29uQ3JlYXRlSW5wdXRDb25uZWN0aW9uAA5vbkdsb2JhbExheW91dAAQcGFydGlhbEVuZE9mZnNldAAScGFydGlhbFN0YXJ0T2Zmc2V0AARwb3N0AAdwdWJsaXNoABVwdWJsaXNoS2V5Ym9hcmRIZWlnaHQACHJlbmFtZVRvAAdyZXBsYWNlAAxyZXF1ZXN0Rm9jdXMAA3J1bgAMc2VsZWN0aW9uRW5kAA5zZWxlY3Rpb25TdGFydAAMc2VuZEtleUV2ZW50AAlzZXRBY3RpdmUAEHNldENvbXBvc2luZ1RleHQADnNldEVkaXRvclN0YXRlAA5zZXRFeHRGaWxlc0RpcgAMc2V0Rm9jdXNhYmxlABdzZXRGb2N1c2FibGVJblRvdWNoTW9kZQAMc2V0U2VsZWN0aW9uAA1zZXRWaXNpYmlsaXR5AA1zaG93U29mdElucHV0AAtzdGFydE9mZnNldAANc3luY2hyb25pemluZwAEdGV4dAAGdGhpcyQwAAd0b0NoYXJzAAh0b1N0cmluZwAJdG9wTWFyZ2luAAl0eXBlZFRleHQAD3VwZGF0ZVNlbGVjdGlvbgALdXBkYXRlU3RhdGUAB3ZhbCRlbmQACHZhbCRyb290AAl2YWwkc3RhcnQACHZhbCR0ZXh0AAV2YWx1ZQAEdmlldwAFd3JpdGUAAXkAnAF+fkQ4eyJiYWNrZW5kIjoiZGV4IiwiY29tcGlsYXRpb24tbW9kZSI6ImRlYnVnIiwiaGFzLWNoZWNrc3VtcyI6ZmFsc2UsIm1pbi1hcGkiOjEsInNoYS0xIjoiYTdhZDE4YTcwNDYwYjc5OWQwNDgyZTQ5N2MxMDlhNzViZjdmOTFkZSIsInZlcnNpb24iOiI4LjEwLjktZGV2In0AAhsCWRwCRBCAACQQEJ0BHAIeHgIcAcQBHAEXAgIZAcQBGlsCGgJZBACcAR4CGQHEARpeAhkBxAEaWgADBA0QEgESAQI+gYAE5B8EAqQgCIKACOAhBQrYHj8BmBoBAcQaAQHwGgIBnBsBAcQdAgGMGQEBhB4BAaAeAQG8HgIBvBsBAfgcAQHsIgEBpB0AAwEBEwIBkCABkCBQgIAE5CNRAYwkAAMBARaQIAGQIAGQIFKAgASMJVMBsCUAAAEBVICABNwlVQH0JQIGCAEdCgMKGRIBEgESARICEgESVoGABOgmAYgguCYBiCCYJwGIINAmAQmwJwEC4CcBArAoAgmIK10ByCkABgEFIQIBAgECAQIBAgECX4GABOgsYgHQLAEBuCsDAZwtAQG0LQEBoC4AAAAAAgAAAE4nAABhJwAAAgAAAGonAABxJwAAAQAAAGEnAAACAAAAeicAAHEnAAACAAAAgScAAHEnAACMKAAAAAAAAAEAAAAAAAAAUAAAAIAoAACgKAAAAAAAAAEAAAAAAAAAUgAAAJgoAACsKAAAAAAAAAAAAAAAAAAAEAAAAAAAAAABAAAAAAAAAAEAAADJAAAAcAAAAAIAAAA0AAAAlAMAAAMAAAA8AAAAZAQAAAQAAAAnAAAANAcAAAUAAABsAAAAbAgAAAYAAAAGAAAAzAsAAAEgAAAmAAAAjAwAAAMgAAAmAAAANhcAAAEQAAAiAAAAzBgAAAIgAADJAAAA+hkAAAQgAAAGAAAATicAAAAgAAAGAAAAiCcAAAMQAAAGAAAAfCgAAAYgAAADAAAAuCgAAAAQAAABAAAA+CgAAA=="

local function b64decode(s)
    local lut = {}
    for i, c in ipairs({"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z","0","1","2","3","4","5","6","7","8","9","+","/"}) do
        lut[c] = i - 1
    end
    local out = {}
    for i = 1, #s, 4 do
        local a = lut[s:sub(i,i)] or 0
        local b = lut[s:sub(i+1,i+1)] or 0
        local c_ch = s:sub(i+2,i+2)
        local d_ch = s:sub(i+3,i+3)
        local c = lut[c_ch] or 0
        local d = lut[d_ch] or 0
        out[#out+1] = string.char(a * 4 + math.floor(b / 16))
        if c_ch ~= "=" and c_ch ~= "" then out[#out+1] = string.char((b % 16) * 16 + math.floor(c / 4)) end
        if d_ch ~= "=" and d_ch ~= "" then out[#out+1] = string.char((c % 4) * 64 + d) end
    end
    return table.concat(out)
end

local function writeDex(cache_dir)
    local dex_path = cache_dir .. "/koboard_ic.dex"
    local bytes = b64decode(DEX_B64)
    local f = io.open(dex_path, "wb")
    if not f then logger.warn("KOBoard: cannot write DEX to " .. dex_path); return nil end
    f:write(bytes)
    f:close()
    return dex_path
end

local function showOverlay(msg)
    logger.info(msg)
    local ok1, UIManager   = pcall(require, "ui/uimanager")
    local ok2, InfoMessage = pcall(require, "ui/widget/infomessage")
    if ok1 and ok2 then
        UIManager:show(InfoMessage:new{ text = msg, timeout = 4 })
    end
end

function KOBoard:isEnabled()
    if not G_reader_settings then return true end
    return G_reader_settings:readSetting(SETTINGS_KEY_ENABLED) ~= false
end

function KOBoard:setEnabled(enabled)
    if G_reader_settings then
        G_reader_settings:saveSetting(SETTINGS_KEY_ENABLED, enabled and true or false)
    end
    if not enabled and self.hideKOBoardIME then
        self:hideKOBoardIME()
    end
end

local function koboard_updater()
    return require("koboard_updater")
end

function KOBoard:checkForUpdates()
    koboard_updater().check()
end

function KOBoard:backgroundUpdateCheck()
    if G_reader_settings and G_reader_settings:readSetting(SETTINGS_KEY_CHECK_UPDATES) == false then
        return
    end

    local ok, Notification = pcall(require, "ui/widget/notification")
    if not ok then return end
    koboard_updater().checkBackground(function(ver)
        Notification:notify(_("KOBoard update available: v") .. ver,
            Notification.SOURCE_ALWAYS_SHOW)
    end)
end

function KOBoard:onResume()
    self:backgroundUpdateCheck()
end

function KOBoard:onLeaveStandby()
    self:backgroundUpdateCheck()
end

function KOBoard:updateMenuItems()
    local Updater = koboard_updater()
    return {
        {
            text = _("Notify on wake when update available"),
            checked_func = function()
                if not G_reader_settings then return true end
                return G_reader_settings:readSetting(SETTINGS_KEY_CHECK_UPDATES) ~= false
            end,
            callback = function()
                if not G_reader_settings then return end
                local enabled = G_reader_settings:readSetting(SETTINGS_KEY_CHECK_UPDATES) ~= false
                G_reader_settings:saveSetting(SETTINGS_KEY_CHECK_UPDATES, not enabled)
            end,
        },
        {
            text_func = function()
                local current = Updater.getInstalledVersion()
                local available = Updater.getAvailableUpdate()
                if available then
                    return _("Update available") .. ": v" .. current .. " -> v" .. available
                end
                return _("Installed version") .. ": v" .. current
            end,
            keep_menu_open = true,
            callback = function()
                self:checkForUpdates()
            end,
        },
    }
end

function KOBoard:onDispatcherRegisterActions()
    Dispatcher:registerAction("koboard_enable", {
        category = "none",
        event = "KOBoardEnable",
        title = _("Enable KOBoard"),
        general = true,
    })
    Dispatcher:registerAction("koboard_disable", {
        category = "none",
        event = "KOBoardDisable",
        title = _("Disable KOBoard"),
        general = true,
    })
    Dispatcher:registerAction("koboard_toggle", {
        category = "none",
        event = "KOBoardToggle",
        title = _("Toggle KOBoard"),
        general = true,
    })
end

function KOBoard:onKOBoardEnable()
    self:setEnabled(true)
    return true
end

function KOBoard:onKOBoardDisable()
    self:setEnabled(false)
    return true
end

function KOBoard:onKOBoardToggle()
    self:setEnabled(not self:isEnabled())
    return true
end

function KOBoard:addToMainMenu(menu_items)
    menu_items.koboard = {
        sorting_hint = "tools",
        text = _("KOBoard"),
        sub_item_table_func = function()
            local update_items = self:updateMenuItems()
            return {
                {
                    text = _("Enable KOBoard"),
                    checked_func = function() return self:isEnabled() end,
                    callback = function(touchmenu_instance)
                        self:setEnabled(not self:isEnabled())
                        if touchmenu_instance then touchmenu_instance:updateItems() end
                    end,
                },
                update_items[1],
                update_items[2],
            }
        end,
    }
end

function KOBoard:deletePluginSettings()
    if G_reader_settings then
        G_reader_settings:delSetting(SETTINGS_KEY_ENABLED)
        G_reader_settings:delSetting(SETTINGS_KEY_CHECK_UPDATES)
    end
    return true
end

local function readDebugFile(android)
    -- Read the debug file written by Java
    local ffi = require("ffi")
    local jvm = android.app.activity.vm
    local act = android.app.activity.clazz
    local path
    android.jni:context(jvm, function(jni)
        local env = jni.env
        local dir = env[0].CallObjectMethod(env, act,
            env[0].GetMethodID(env, env[0].GetObjectClass(env, act),
                "getExternalFilesDir", "(Ljava/lang/String;)Ljava/io/File;"), nil)
        if dir == nil then return end
        local jp = env[0].CallObjectMethod(env, dir,
            env[0].GetMethodID(env, env[0].GetObjectClass(env, dir),
                "getAbsolutePath", "()Ljava/lang/String;"))
        local u = env[0].GetStringUTFChars(env, jp, nil)
        path = ffi.string(u) .. "/koboard_debug.txt"
        env[0].ReleaseStringUTFChars(env, jp, u)
    end)
    if not path then return nil end
    local f = io.open(path, "r")
    if not f then return nil end
    local content = f:read("*a")
    f:close()
    -- Clear the file after reading
    local fw = io.open(path, "w"); if fw then fw:close() end
    return content
end

local function getCacheDir(android)
    local ffi = require("ffi")
    local jvm = android.app.activity.vm
    local act = android.app.activity.clazz
    local dir
    android.jni:context(jvm, function(jni)
        local env = jni.env
        local cf = env[0].CallObjectMethod(env, act,
            env[0].GetMethodID(env, env[0].GetObjectClass(env, act),
                "getCacheDir", "()Ljava/io/File;"))
        local jp = env[0].CallObjectMethod(env, cf,
            env[0].GetMethodID(env, env[0].GetObjectClass(env, cf),
                "getAbsolutePath", "()Ljava/lang/String;"))
        local u = env[0].GetStringUTFChars(env, jp, nil)
        dir = ffi.string(u)
        env[0].ReleaseStringUTFChars(env, jp, u)
        env[0].DeleteLocalRef(env, cf)
        env[0].DeleteLocalRef(env, jp)
    end)
    return dir
end

local function loadClasses(android, dex_path)
    local jvm = android.app.activity.vm
    local act = android.app.activity.clazz
    local cache_dir = dex_path:match("(.*)/[^/]+$")
    local opt_dir = cache_dir .. "/koboard_opt"
    os.execute("rm -rf " .. opt_dir .. " && mkdir -p " .. opt_dir)

    return android.jni:context(jvm, function(jni)
        local env = jni.env
        local function jstr(s) return env[0].NewStringUTF(env, s) end

        local dcl_cls  = env[0].FindClass(env, "dalvik/system/DexClassLoader")
        local dcl_ctor = env[0].GetMethodID(env, dcl_cls, "<init>",
            "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/ClassLoader;)V")
        local cl_mid   = env[0].GetMethodID(env, env[0].GetObjectClass(env, act),
            "getClassLoader", "()Ljava/lang/ClassLoader;")
        local parent   = env[0].CallObjectMethod(env, act, cl_mid)

        local jd = jstr(dex_path); local jo = jstr(opt_dir)
        local dcl = env[0].NewObject(env, dcl_cls, dcl_ctor, jd, jo, nil, parent)
        env[0].DeleteLocalRef(env, jd); env[0].DeleteLocalRef(env, jo)
        env[0].DeleteLocalRef(env, parent)
        if dcl == nil then logger.warn("KOBoard: DexClassLoader failed"); return nil end

        local load_mid = env[0].GetMethodID(env, env[0].GetObjectClass(env, dcl),
            "loadClass", "(Ljava/lang/String;)Ljava/lang/Class;")
        local function loadCls(name)
            local jn = jstr(name)
            local c  = env[0].CallObjectMethod(env, dcl, load_mid, jn)
            env[0].DeleteLocalRef(env, jn)
            if c == nil then logger.warn("KOBoard: loadClass failed: " .. name); return nil end
            return env[0].NewGlobalRef(env, c)
        end

        local classes = {
            show = loadCls("org.koreader.koboard.KOBoardShow"),
        }
        env[0].DeleteLocalRef(env, dcl)
        if not classes.show then return nil end
        logger.info("KOBoard: DEX classes loaded")
        return classes
    end)
end

local function getExtFilesDir(android)
    local ffi = require("ffi")
    local jvm = android.app.activity.vm
    local act = android.app.activity.clazz
    local dir
    android.jni:context(jvm, function(jni)
        local env = jni.env
        local d = env[0].CallObjectMethod(env, act,
            env[0].GetMethodID(env, env[0].GetObjectClass(env, act),
                "getExternalFilesDir", "(Ljava/lang/String;)Ljava/io/File;"), nil)
        if d == nil then return end
        local jp = env[0].CallObjectMethod(env, d,
            env[0].GetMethodID(env, env[0].GetObjectClass(env, d),
                "getAbsolutePath", "()Ljava/lang/String;"))
        local u = env[0].GetStringUTFChars(env, jp, nil)
        dir = ffi.string(u)
        env[0].ReleaseStringUTFChars(env, jp, u)
    end)
    return dir
end

local function makeIMEFunctions(android, classes)
    local ffi = require("ffi")
    local jvm = android.app.activity.vm
    local act = android.app.activity.clazz

    local function showIME(text, selection_start, selection_end)
        android.jni:context(jvm, function(jni)
            local env = jni.env
            local function jstr(s) return env[0].NewStringUTF(env, s) end
            local svc = jstr("input_method")
            local imm = jni:callObjectMethod(act, "getSystemService",
                "(Ljava/lang/String;)Ljava/lang/Object;", svc)
            env[0].DeleteLocalRef(env, svc)

            local ext_file = env[0].CallObjectMethod(env, act,
                env[0].GetMethodID(env, env[0].GetObjectClass(env, act),
                    "getExternalFilesDir", "(Ljava/lang/String;)Ljava/io/File;"), nil)
            local editor_text = jstr(text or "")
            local ctor = env[0].GetMethodID(env, classes.show, "<init>",
                "(Landroid/view/inputmethod/InputMethodManager;Landroid/app/Activity;Ljava/io/File;Ljava/lang/String;II)V")
            local shower = env[0].NewObject(env, classes.show, ctor, imm, act,
                ext_file, editor_text,
                ffi.cast("jint", selection_start or 0),
                ffi.cast("jint", selection_end or selection_start or 0))
            local run_mid = env[0].GetMethodID(env, env[0].GetObjectClass(env, act),
                "runOnUiThread", "(Ljava/lang/Runnable;)V")
            env[0].CallVoidMethod(env, act, run_mid, shower)

            env[0].DeleteLocalRef(env, imm)
            env[0].DeleteLocalRef(env, ext_file)
            env[0].DeleteLocalRef(env, editor_text)
            env[0].DeleteLocalRef(env, shower)
        end)
    end

    local function syncIME(text, selection_start, selection_end)
        android.jni:context(jvm, function(jni)
            local env = jni.env
            local editor_text = env[0].NewStringUTF(env, text or "")
            local update = env[0].GetStaticMethodID(env, classes.show,
                "updateState", "(Ljava/lang/String;II)V")
            env[0].CallStaticVoidMethod(env, classes.show, update, editor_text,
                ffi.cast("jint", selection_start or 0),
                ffi.cast("jint", selection_end or selection_start or 0))
            env[0].DeleteLocalRef(env, editor_text)
        end)
    end

    local function hideIME()
        android.jni:context(jvm, function(jni)
            local env = jni.env
            local deactivate = env[0].GetStaticMethodID(env, classes.show,
                "hide", "()V")
            env[0].CallStaticVoidMethod(env, classes.show, deactivate)

            local function jstr(s) return env[0].NewStringUTF(env, s) end
            local win   = jni:callObjectMethod(act, "getWindow", "()Landroid/view/Window;")
            local decor = jni:callObjectMethod(win, "getDecorView", "()Landroid/view/View;")
            local token = jni:callObjectMethod(decor, "getWindowToken", "()Landroid/os/IBinder;")
            local svc   = jstr("input_method")
            local imm   = jni:callObjectMethod(act, "getSystemService",
                "(Ljava/lang/String;)Ljava/lang/Object;", svc)
            env[0].DeleteLocalRef(env, svc)
            jni:callBooleanMethod(imm, "hideSoftInputFromWindow",
                "(Landroid/os/IBinder;I)Z", token, 0)
            env[0].DeleteLocalRef(env, win)
            env[0].DeleteLocalRef(env, decor)
            env[0].DeleteLocalRef(env, token)
            env[0].DeleteLocalRef(env, imm)
        end)
    end

    return showIME, hideIME, syncIME
end

function KOBoard:init()
    self:onDispatcherRegisterActions()
    if self.ui and self.ui.menu then
        self.ui.menu:registerToMainMenu(self)
    end
    self:backgroundUpdateCheck()

    local ok, android = pcall(require, "android")
    if not ok then logger.warn("KOBoard: no android module:", android); return end

    local cache_dir = getCacheDir(android)
    if not cache_dir then showOverlay("KOBoard: no cache dir"); return end

    local dex_path = writeDex(cache_dir)
    if not dex_path then showOverlay("KOBoard: DEX write failed"); return end

    local ok2, classes = pcall(loadClasses, android, dex_path)
    if not ok2 or not classes then showOverlay("KOBoard: DEX load failed"); return end

    local ext_dir = getExtFilesDir(android)
    if not ext_dir then showOverlay("KOBoard: no ext dir"); return end
    local input_path = ext_dir .. "/koboard_input"
    local input_snapshot_path = ext_dir .. "/koboard_input.processing"
    local backspace_path = ext_dir .. "/koboard_bs"
    local keyboard_height_path = ext_dir .. "/koboard_height"

    local ok3, showIME, hideIME, syncIME = pcall(makeIMEFunctions, android, classes)
    if not ok3 then showOverlay("KOBoard: IME setup failed"); return end

    local ok4, VK = pcall(require, "ui/widget/virtualkeyboard")
    local ok5, UIManager = pcall(require, "ui/uimanager")
    if not ok4 then showOverlay("KOBoard: no virtualkeyboard"); return end
    if not ok5 then showOverlay("KOBoard: no UIManager"); return end

    local current_vk = nil
    local kb_active = false
    local original_showKeyboard = VK.showKeyboard
    local original_hideKeyboard = VK.hideKeyboard
    local original_init = VK.init
    local last_editor_text = nil
    local last_editor_cursor = nil
    local last_keyboard_height = nil
    local reserved_keyboard_height = nil

    -- InputDialog recreates its VirtualKeyboard while re-laying itself out.
    -- Carry the measured IME height into that replacement so the resize settles
    -- after one pass instead of repeatedly reverting to the default height.
    VK.init = function(vk, ...)
        original_init(vk, ...)
        if reserved_keyboard_height and vk.dimen
                and reserved_keyboard_height > vk.dimen.h then
            vk.dimen.h = reserved_keyboard_height
        end
    end

    local function utf16Offset(charlist, charpos)
        local offset = 0
        for i = 1, math.min((charpos or 1) - 1, #charlist) do
            offset = offset + (#charlist[i] == 4 and 2 or 1)
        end
        return offset
    end

    local function charPosFromUtf16(text, offset)
        local chars = require("util").splitToChars(text)
        local units = 0
        for i = 1, #chars do
            local next_units = units + (#chars[i] == 4 and 2 or 1)
            if next_units > offset then return i end
            units = next_units
        end
        return #chars + 1
    end

    local function editorState()
        local inputbox = current_vk and current_vk.inputbox
        if not inputbox then return "", 0 end
        local text = inputbox:getText() or ""
        local chars = require("util").splitToChars(text)
        local cursor = utf16Offset(chars, inputbox.charpos or 1)
        return text, cursor
    end

    local function rememberEditorState(text, cursor)
        last_editor_text = text
        last_editor_cursor = cursor
    end

    local function clearPendingInput()
        pcall(os.remove, input_path)
        pcall(os.remove, input_snapshot_path)
        pcall(os.remove, backspace_path)
        pcall(os.remove, keyboard_height_path)
    end

    local function updateKeyboardHeight()
        local height_file = io.open(keyboard_height_path, "r")
        if not height_file then return end
        local height = tonumber(height_file:read("*a"))
        height_file:close()
        if not height or height <= 0 or height == last_keyboard_height then return end

        local vk = current_vk
        if not (vk and vk.dimen) then return end
        last_keyboard_height = height
        -- Ignore navigation-bar insets and keyboards shorter than KOReader's
        -- normal reservation; only an overlap requires a dialog re-layout.
        if height <= vk.dimen.h then return end
        reserved_keyboard_height = height
        vk.dimen.h = height

        -- InputDialog sizes itself from the virtual keyboard dimensions. Although
        -- KOBoard does not draw that keyboard, exposing the Android IME inset here
        -- keeps the dialog and its buttons above the system keyboard.
        local parent = vk.inputbox and vk.inputbox.parent
        if parent and parent.onKeyboardHeightChanged then
            pcall(parent.onKeyboardHeightChanged, parent)
        end
    end

    local function deleteChar()
        if current_vk and current_vk.delChar and pcall(current_vk.delChar, current_vk) then
            return
        end
        if current_vk and current_vk.inputbox and current_vk.inputbox.delChar then
            pcall(current_vk.inputbox.delChar, current_vk.inputbox)
        end
    end

    local function addText(text)
        if not (current_vk and current_vk.addChar) then return end
        for ch in text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            pcall(current_vk.addChar, current_vk, ch)
        end
    end

    local function pollInput()
        if not kb_active then return end
        updateKeyboardHeight()
        -- Claim a complete snapshot before reading it. Java publishes with an
        -- atomic rename, so it can immediately create the next state without
        -- Lua truncating or deleting data that Java is still writing.
        pcall(os.remove, input_snapshot_path)
        local claimed = os.rename(input_path, input_snapshot_path)
        local input = claimed and io.open(input_snapshot_path, "r") or nil
        if input then
            local content = input:read("*a")
            input:close()
            pcall(os.remove, input_snapshot_path)
            for line in content:gmatch("[^\n]+") do
                if line == "BS" then
                    deleteChar()
                elseif line:sub(1, 3) == "CH:" then
                    addText(line:sub(4))
                else
                    local sel_start, sel_end, encoded = line:match("^ST:(%d+):(%d+):(.*)$")
                    if sel_start then
                        local text = b64decode(encoded)
                        local inputbox = current_vk and current_vk.inputbox
                        if inputbox then
                            if text ~= inputbox:getText() then
                                inputbox.is_text_edited = true
                            end
                            inputbox:setText(text, true)
                            local cursor_pos = charPosFromUtf16(text, tonumber(sel_end))
                            inputbox:moveCursorToCharPos(cursor_pos)
                            rememberEditorState(text, tonumber(sel_end))
                        end
                    end
                end
            end
        end

        local f = io.open(backspace_path, "r")
        if f then
            f:close()
            pcall(os.remove, backspace_path)
            deleteChar()
        end

        local text, cursor = editorState()
        if text ~= last_editor_text or cursor ~= last_editor_cursor then
            rememberEditorState(text, cursor)
            pcall(syncIME, text, cursor, cursor)
        end
        UIManager:scheduleIn(0.05, pollInput)
    end

    function self:hideKOBoardIME()
        if not kb_active and not current_vk then return end
        local vk = current_vk
        kb_active = false
        current_vk = nil
        rememberEditorState(nil, nil)
        last_keyboard_height = nil
        clearPendingInput()
        if vk then vk.visible = false end
        pcall(hideIME)
    end

    VK.showKeyboard = function(vk, ...)
        if not self:isEnabled() then
            return original_showKeyboard(vk, ...)
        end
        if kb_active and current_vk == vk then
            local text, cursor = editorState()
            rememberEditorState(text, cursor)
            local ok, err = pcall(showIME, text, cursor, cursor)
            if not ok then showOverlay("KOBoard error: " .. tostring(err)) end
            return
        end
        if kb_active or vk.visible then return end
        -- A final IME update may arrive while the previous editor is closing.
        -- Do not let that stale snapshot overwrite this editor's initial text.
        clearPendingInput()
        current_vk = vk
        kb_active = true
        vk.visible = true
        -- InputText opens its keyboard before applying the cursor position from
        -- the tap that opened it. Defer showing the IME until that tap handler
        -- has finished so Android receives the final KOReader cursor position.
        UIManager:scheduleIn(0.05, function()
            if not kb_active or current_vk ~= vk then return end
            local text, cursor = editorState()
            rememberEditorState(text, cursor)
            local ok, err = pcall(showIME, text, cursor, cursor)
            if not ok then showOverlay("KOBoard error: " .. tostring(err)) end
        end)
        UIManager:scheduleIn(0.15, pollInput)
    end

    VK.hideKeyboard = function(vk, ...)
        if not kb_active then
            return original_hideKeyboard(vk, ...)
        end
        kb_active = false
        current_vk = nil
        rememberEditorState(nil, nil)
        last_keyboard_height = nil
        clearPendingInput()
        vk.visible = false
        pcall(hideIME)
    end

end

require("koboard_insert_menu")

return KOBoard
