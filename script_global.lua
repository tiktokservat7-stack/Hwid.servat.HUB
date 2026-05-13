-- ==============================================
-- SCRIPT ROBLOX - Système HWID GLOBAL v3.1
-- Fonctionne dans TOUS les pays du monde 🌍
-- ==============================================

-- 📝 Configuration
local API_URL = "https://YOUR_NGROK_URL_HERE.ngrok-free.app"  -- Remplacer par votre URL NGROK
local PLAYER_KEY = "YOUR-KEY-HERE"  -- Remplacer par votre clé
local PLAYER = game.Players.LocalPlayer

-- Variables globales
local HWID = game:GetService("HttpService"):GenerateGUID(false)
local ROBLOX_ID = tostring(PLAYER.UserId)
local VERIFIED = false
local LAST_PING = tick()

print("[🔐] HWID SYSTEM v3.1 - Initialisation...")
print("[🆔] HWID:", HWID)
print("[👤] Roblox ID:", ROBLOX_ID)
print("[🌐] API URL:", API_URL)

-- ==============================================
-- FONCTION DE VÉRIFICATION AVEC RETRY
-- ==============================================
local function verifyKeyWithRetry(maxRetries, retryDelay)
    maxRetries = maxRetries or 3
    retryDelay = retryDelay or 2
    
    for attempt = 1, maxRetries do
        print("[🔄] Tentative " .. attempt .. "/" .. maxRetries .. "...")
        
        local startTime = tick()
        local success, response = pcall(function()
            return game:GetService("HttpService"):PostAsync(
                API_URL .. "/verify-key",
                game:GetService("HttpService"):JSONEncode({
                    key = PLAYER_KEY,
                    hwid = HWID,
                    roblox_id = ROBLOX_ID
                }),
                Enum.HttpContentType.ApplicationJson,
                false
            )
        end)
        
        local responseTime = tick() - startTime
        
        -- Erreur de connexion réseau
        if not success then
            print("[⚠️] Erreur réseau: " .. tostring(response))
            print("[📡] Latence: " .. math.floor(responseTime * 1000) .. "ms")
            
            if attempt < maxRetries then
                print("[⏳] Attente de " .. retryDelay .. "s avant retry...")
                wait(retryDelay)
            end
        else
            -- Réponse reçue
            local data = game:GetService("HttpService"):JSONDecode(response)
            print("[📡] Latence: " .. math.floor(responseTime * 1000) .. "ms")
            print("[📋] Réponse: " .. response)
            
            -- Vérification réussie
            if data.valid == true then
                print("[✅] " .. data.message)
                print("[🟢] Accès AUTORISÉ!")
                return true, data
            end
            
            -- Kicked (clé désactivée)
            if data.error == "kicked" or (data.error and string.find(data.error, "kick")) then
                print("[🚫] " .. (data.reason or "Vous avez été kické"))
                return false, data
            end
            
            -- Erreur de validation
            print("[❌] " .. (data.error or "Erreur inconnue"))
            
            -- Si retry est indiqué
            if data.retry == true and attempt < maxRetries then
                print("[⏳] Le serveur demande un retry. Attente de " .. retryDelay .. "s...")
                wait(retryDelay)
            else
                return false, data
            end
        end
    end
    
    print("[❌] Épuisement des tentatives de vérification")
    return false, nil
end

-- ==============================================
-- FONCTION DE PING PÉRIODIQUE
-- ==============================================
local function pingServer()
    while VERIFIED do
        wait(60)  -- Ping toutes les 60 secondes
        
        local success, response = pcall(function()
            return game:GetService("HttpService"):PostAsync(
                API_URL .. "/verify-key",
                game:GetService("HttpService"):JSONEncode({
                    key = PLAYER_KEY,
                    hwid = HWID,
                    roblox_id = ROBLOX_ID
                }),
                Enum.HttpContentType.ApplicationJson,
                false
            )
        end)
        
        if success then
            local data = game:GetService("HttpService"):JSONDecode(response)
            if data.valid then
                LAST_PING = tick()
                print("[✅] Ping OK - Connecté au serveur")
            else
                print("[⚠️] Ping échoué - Clé invalide")
                VERIFIED = false
                break
            end
        else
            print("[⚠️] Ping réseau échoué (continuer malgré tout)")
        end
    end
end

-- ==============================================
-- FONCTION DE GESTION DU KICK
-- ==============================================
local function handleKick(reason)
    print("[🚫] VOUS AVEZ ÉTÉ KICKED")
    print("[📝] Raison: " .. (reason or "Aucune raison fournie"))
    print("[🌐] Connectez-vous au Discord pour plus d'informations")
    
    -- Effacer les outils, assets, etc.
    PLAYER.Backpack:ClearAllChildren()
    PLAYER.PlayerGui:ClearAllChildren()
    
    -- Afficher un message et attendre 3 secondes avant de quitter
    warn("❌ KICKED - Reconnexion dans 3s...")
    wait(3)
    
    PLAYER:Kick("❌ Vous avez été kické du serveur. Raison: " .. (reason or "Aucune"))
end

-- ==============================================
-- AFFICHER INFOS GLOBALES
-- ==============================================
print("\n╔════════════════════════════════════════╗")
print("║   🌍 SYSTÈME HWID GLOBAL v3.1         ║")
print("║   ✅ Fonctionne dans TOUS les pays    ║")
print("╚════════════════════════════════════════╝\n")

-- ==============================================
-- LANCER LA VÉRIFICATION
-- ==============================================
print("[🔄] Vérification de la clé en cours...\n")

local verified, response = verifyKeyWithRetry(3, 2)

if verified then
    print("\n[🟢] SYSTÈME ACTIVÉ - Bienvenue!")
    VERIFIED = true
    
    -- Afficher les infos de réponse
    if response and response.network_quality then
        print("[📡] Qualité réseau: " .. response.network_quality)
    end
    
    -- Lancer le ping périodique
    task.spawn(pingServer)
    
    -- Ici vous pouvez ajouter le reste du script
    print("\n[💡] Le script Roblox peut maintenant s'exécuter normalement")
    print("[📊] Vous êtes connecté au système global")
    print("[🕐] Dernière connexion: " .. os.date("%H:%M:%S"))
    
else
    print("\n[❌] ACCÈS REFUSÉ - Vérification échouée")
    if response then
        print("[📝] Erreur: " .. (response.error or "Erreur inconnue"))
    end
    
    -- Attendre 5 secondes puis quitter
    wait(5)
    PLAYER:Kick("❌ Vérification HWID échouée. Réessayez plus tard.")
end

-- ==============================================
-- Cleanup en cas de déconnexion
-- ==============================================
PLAYER.Parent = nil
task.wait(1)
VERIFIED = false
print("[🔌] Déconnexion du système HWID")
