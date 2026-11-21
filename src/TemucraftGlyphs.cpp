/*
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 */

// Glyphs of look: new looks for pets, summons and shapeshift forms. Purely cosmetic.
//
// - Looks are in `mod_temucraft_glyph_look` (world): kind 1 a summon by creature entry (Warlock demons, Death Knight
//   ghoul and gargoyle, Mage water elemental, Shaman wolves and elementals, Priest shadowfiend, Druid treants),
//   kind 2 a hunter pet family, kind 3 a shapeshift form. Each look has a race mask, a class mask and the result of
//   the Model Animation Checker (Anim, AnimNeed); a look whose model lacks an animation the normal model has is
//   hidden (Temucraft.Glyphs.AnimCheck).
// - Each look has a glyph item. Using it teaches the look to the whole account (characters table
//   `mod_temucraft_account_collection` kind 9). Sources: the glyph vendor (Lysandra Inkwell, beside the innkeeper of each capital;
//   each class sees its own glyphs), the Temucraft shop, drops, class quests at the vendor, and Inscription (written
//   at the vendor by a scribe with the skill and the reagents in `mod_temucraft_glyph_recipe`).
// - Each character picks one look per pet or form (`mod_temucraft_glyph_choice`): .temucraft glyph, the vendor's gossip, or the
//   TemucraftGlyphs addon (addon prefix TGL). The look is put on when the pet or summon appears and when the form
//   changes, and is kept when something restores the normal model.
// - A costume (mod-temucraft-costumes) still wins over a form look; a look chosen here wins over a shop form glyph.
//
// Addon messages (prefix TGL). Addon -> server: HELLO, LIST, APPLY~look, RESET~kind~target.
// Server -> addon: OPEN, BEGIN~slots, SLOT~kind~target~chosen~name, LOOK~id~kind~target~name, END, NEW~look.

#include "Chat.h"
#include "CommandScript.h"
#include "Config.h"
#include "Creature.h"
#include "CreatureScript.h"
#include "DatabaseEnv.h"
#include "DBCStores.h"
#include "Item.h"
#include "ItemScript.h"
#include "ObjectMgr.h"
#include "Optional.h"
#include "Pet.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "ScriptedGossip.h"
#include "SpellAuraEffects.h"
#include "StringFormat.h"
#include "TemucraftAddonMessage.h"
#include "TemucraftModuleText.h"
#include "Tokenize.h"
#include "WorldSession.h"
#include <algorithm>
#include <cstdlib>
#include <map>
#include <mutex>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

using namespace Acore::ChatCommands;

namespace
{
    constexpr char const* MODULE = "mod-temucraft-glyphs";
    constexpr char const* PREFIX = "TGL";

    enum Kind : uint8 { KIND_CREATURE = 1, KIND_FAMILY = 2, KIND_FORM = 3 };
    enum Source : uint8 { SRC_VENDOR = 1, SRC_SHOP = 2, SRC_DROP = 4, SRC_QUEST = 8, SRC_INSCRIPTION = 16 };

    // gossip opened on the player (the look menu)
    constexpr uint32 SENDER_MAIN = 0x6E00, SENDER_SLOT = 0x6E01, SENDER_PICK = 0x6E02, SENDER_DEFAULT = 0x6E03;
    constexpr uint32 ACTION_MAIN = 0, ACTION_RESET_ALL = 1;
    constexpr uint32 SLOT_CODE = 1000000;   // gossip action of a slot = kind * SLOT_CODE + target
    // gossip of the vendor
    constexpr uint32 VENDOR_SENDER = GOSSIP_SENDER_MAIN, INSCRIBE_SENDER = GOSSIP_SENDER_MAIN + 1;
    constexpr uint32 V_BUY = 1, V_LOOKS = 2, V_INSCRIBE = 3;

    enum Text : uint32
    {
        T_OFF = 1, T_NEW, T_KNOWN, T_OTHER_CHAR, T_SLOT, T_DEFAULT_LOOK, T_BACK, T_RESET_ALL, T_NONE, T_USING,
        T_SLOT_RESET, T_ALL_RESET, T_CANT_USE, T_UNKNOWN, T_GM_UNLOCKED, T_GM_UNLOCKED_ALL, T_LIST_LINE, T_IN_USE,
        T_IS_KNOWN, T_NOT_KNOWN, T_V_BUY, T_V_LOOKS, T_V_INSCRIBE, T_RECIPE, T_NO_REAGENTS, T_BAGS_FULL, T_NO_RECIPES,
        T_WROTE, T_LIST_HEAD, T_DEFAULT_WORD
    };
    char const* Say(Player* p, uint32 id, char const* fallback) { return TemucraftModuleText(MODULE, p, id, fallback); }

    struct Look
    {
        uint32 id = 0;
        std::string name;
        uint8 kind = 0;
        uint32 target = 0;
        uint32 display = 0;
        float scale = 1.0f;
        uint32 raceMask = 0, classMask = 0;
        uint32 anim = 0, animNeed = 0;
        uint32 item = 0;
        uint8 source = 0;
        std::string slotName;    // what it changes, e.g. "Imp" or "Cat Form" (the Comment column)
    };

    struct Recipe
    {
        uint32 item = 0;
        uint32 skill = 1, grey = 0;
        std::pair<uint32, uint32> reagents[3];
    };

    struct Settings
    {
        bool enable = true, pets = true, forms = true, animCheck = true, unlockAll = false, autoApply = true, announce = true;
        bool inscription = true, inscriptionSkillUp = true, beatShopFormGlyphs = true;
        uint32 vendorText = 608840;
        uint32 shopVendor = 608004, shopCost = 3202;
        std::unordered_map<uint32, uint32> entryAlias, formAlias;
    } cfg;

    using SlotKey = uint64;
    SlotKey Key(uint8 kind, uint32 target) { return (uint64(kind) << 32) | target; }

    std::map<uint32, Look> looks;                                     // look id -> look (in id order)
    std::unordered_map<uint32, uint32> byItem;                        // glyph item -> look id
    std::map<uint32, Recipe> recipes;                                 // glyph item -> recipe
    std::unordered_set<uint32> shopFormDisplays;                      // displays mod-temucraft-shop's form glyphs put on

    // account and character data, shared by all map threads
    std::mutex dataLock;
    std::unordered_map<uint32, std::unordered_set<uint32>> unlocked;  // account -> look ids
    std::unordered_map<uint32, std::unordered_map<SlotKey, uint32>> choices;   // character guid -> slot -> look id
    std::unordered_set<uint32> withAddon;                             // characters whose client has the addon
    thread_local bool applying = false;                               // we are setting a display ourselves

    std::unordered_map<uint32, uint32> ParseAliases(std::string const& text)
    {
        std::unordered_map<uint32, uint32> out;
        for (std::string_view pair : Acore::Tokenize(text, ',', false))
        {
            size_t const colon = pair.find(':');
            if (colon == std::string_view::npos)
                continue;
            uint32 const from = uint32(std::strtoul(std::string(pair.substr(0, colon)).c_str(), nullptr, 10));
            uint32 const to = uint32(std::strtoul(std::string(pair.substr(colon + 1)).c_str(), nullptr, 10));
            if (from && to)
                out[from] = to;
        }
        return out;
    }

    void LoadSettings()
    {
        cfg.enable = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.Enable", true);
        cfg.pets = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.Pets", true);
        cfg.forms = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.Forms", true);
        cfg.animCheck = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.AnimCheck", true);
        cfg.unlockAll = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.UnlockAll", false);
        cfg.autoApply = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.AutoApply", true);
        cfg.announce = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.AnnounceUnlock", true);
        cfg.entryAlias = ParseAliases(sConfigMgr->GetOption<std::string>("Temucraft.Glyphs.EntryAliases", "37994:510"));
        cfg.formAlias = ParseAliases(sConfigMgr->GetOption<std::string>("Temucraft.Glyphs.FormAliases", "8:5,27:29"));
        cfg.vendorText = sConfigMgr->GetOption<uint32>("Temucraft.Glyphs.VendorText", 608840);
        cfg.inscription = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.Inscription.Enable", true);
        cfg.inscriptionSkillUp = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.Inscription.SkillUp", true);
        cfg.shopVendor = sConfigMgr->GetOption<uint32>("Temucraft.Glyphs.Shop.Vendor", 608004);
        cfg.shopCost = sConfigMgr->GetOption<uint32>("Temucraft.Glyphs.Shop.ExtendedCost", 3202);
        cfg.beatShopFormGlyphs = sConfigMgr->GetOption<bool>("Temucraft.Glyphs.Shop.BeatFormGlyphs", true);
    }

    bool AnimOk(Look const& l) { return !cfg.animCheck || (l.anim & l.animNeed) == l.animNeed; }
    bool KindOn(uint8 kind) { return kind == KIND_FORM ? cfg.forms : cfg.pets; }

    void LoadLooks()
    {
        looks.clear();
        byItem.clear();
        uint32 hidden = 0;
        if (QueryResult r = WorldDatabase.Query("SELECT `ID`, `Name`, `Kind`, `Target`, `Display`, `Scale`, `RaceMask`, `ClassMask`, "
            "`Anim`, `AnimNeed`, `Item`, `Source`, `Comment` FROM `mod_temucraft_glyph_look` ORDER BY `ID`"))
        {
            do
            {
                Field* f = r->Fetch();
                Look l;
                l.id = f[0].Get<uint32>();
                l.name = f[1].Get<std::string>();
                l.kind = f[2].Get<uint8>();
                l.target = f[3].Get<uint32>();
                l.display = f[4].Get<uint32>();
                l.scale = f[5].Get<float>();
                l.raceMask = f[6].Get<uint32>();
                l.classMask = f[7].Get<uint32>();
                l.anim = f[8].Get<uint32>();
                l.animNeed = f[9].Get<uint32>();
                l.item = f[10].Get<uint32>();
                l.source = f[11].Get<uint8>();
                l.slotName = f[12].Get<std::string>();
                if (l.kind < KIND_CREATURE || l.kind > KIND_FORM || !l.display || l.scale <= 0.0f)
                {
                    LOG_ERROR("module", "mod-temucraft-glyphs: look {} has a bad kind, display or scale, skipped", l.id);
                    continue;
                }
                if (l.slotName.empty())
                    l.slotName = l.name;
                if (!AnimOk(l))
                {
                    ++hidden;
                    LOG_INFO("module", "mod-temucraft-glyphs: look {} ({}) is hidden: its model lacks animations ({} of {})", l.id, l.name, l.anim, l.animNeed);
                }
                if (l.item)
                    byItem[l.item] = l.id;
                looks[l.id] = l;
            } while (r->NextRow());
        }

        recipes.clear();
        if (QueryResult r = WorldDatabase.Query("SELECT `Item`, `Skill`, `SkillGrey`, `Reagent1`, `Count1`, `Reagent2`, `Count2`, `Reagent3`, `Count3` FROM `mod_temucraft_glyph_recipe`"))
        {
            do
            {
                Field* f = r->Fetch();
                Recipe rec;
                rec.item = f[0].Get<uint32>();
                rec.skill = f[1].Get<uint32>();
                rec.grey = f[2].Get<uint32>();
                for (uint8 i = 0; i < 3; ++i)
                    rec.reagents[i] = { f[3 + i * 2].Get<uint32>(), f[4 + i * 2].Get<uint32>() };
                if (sObjectMgr->GetItemTemplate(rec.item))
                    recipes[rec.item] = rec;
            } while (r->NextRow());
        }

        // the displays mod-temucraft-shop's form glyphs put on: a look chosen here may replace them
        shopFormDisplays.clear();
        if (WorldDatabase.Query("SHOW TABLES LIKE 'mod_temucraft_shop_form_glyph'"))
            if (QueryResult r = WorldDatabase.Query("SELECT `DisplayAlliance`, `DisplayHorde` FROM `mod_temucraft_shop_form_glyph`"))
                do
                {
                    for (uint8 i = 0; i < 2; ++i)
                        if (uint32 d = r->Fetch()[i].Get<uint32>())
                            shopFormDisplays.insert(d);
                } while (r->NextRow());

        LOG_INFO("server.loading", ">> mod-temucraft-glyphs: {} looks ({} hidden by the animation check), {} Inscription recipes", looks.size(), hidden, recipes.size());
    }

    // shop glyphs are sold by the shop's glyph vendor; added at startup so the shop's own SQL can be re-run freely
    void AddShopItems()
    {
        if (!cfg.shopVendor || !sObjectMgr->GetCreatureTemplate(cfg.shopVendor))
            return;
        if (cfg.shopCost && !sItemExtendedCostStore.LookupEntry(cfg.shopCost))
        {
            LOG_ERROR("module", "mod-temucraft-glyphs: Temucraft.Glyphs.Shop.ExtendedCost {} does not exist, shop glyphs not added", cfg.shopCost);
            return;
        }
        uint32 added = 0;
        for (auto const& [id, l] : looks)
        {
            if (!(l.source & SRC_SHOP) || !l.item || !sObjectMgr->GetItemTemplate(l.item))
                continue;
            VendorItemData const* list = sObjectMgr->GetNpcVendorItemList(cfg.shopVendor);
            if (list && list->FindItemCostPair(l.item, cfg.shopCost))
                continue;
            sObjectMgr->AddVendorItem(cfg.shopVendor, l.item, 0, 0, cfg.shopCost, false);
            ++added;
        }
        if (added)
            LOG_INFO("server.loading", ">> mod-temucraft-glyphs: {} glyphs added to shop vendor {}", added, cfg.shopVendor);
    }

    uint32 EntryAlias(uint32 entry) { auto it = cfg.entryAlias.find(entry); return it == cfg.entryAlias.end() ? entry : it->second; }
    uint32 FormAlias(uint32 form) { auto it = cfg.formAlias.find(form); return it == cfg.formAlias.end() ? form : it->second; }
    uint32 Account(Player const* p) { return p->GetSession()->GetAccountId(); }
    uint32 Guid(Player const* p) { return p->GetGUID().GetCounter(); }

    Look const* FindLook(uint32 id) { auto it = looks.find(id); return it == looks.end() ? nullptr : &it->second; }

    bool Unlocked(Player const* p, uint32 lookId)
    {
        if (cfg.unlockAll)
            return true;
        std::lock_guard<std::mutex> guard(dataLock);
        auto it = unlocked.find(Account(p));
        return it != unlocked.end() && it->second.count(lookId);
    }

    // may this character use the look (race, class, animations, kind switched on)
    bool Fits(Player const* p, Look const& l)
    {
        return KindOn(l.kind) && AnimOk(l) && (!l.raceMask || (l.raceMask & p->getRaceMask())) && (!l.classMask || (l.classMask & p->getClassMask()));
    }
    bool Usable(Player const* p, Look const& l) { return Fits(p, l) && Unlocked(p, l.id); }

    // the look this character chose for a slot, if it may still use it
    Look const* Chosen(Player const* p, SlotKey key)
    {
        uint32 id = 0;
        {
            std::lock_guard<std::mutex> guard(dataLock);
            auto c = choices.find(Guid(p));
            if (c == choices.end())
                return nullptr;
            auto s = c->second.find(key);
            if (s == c->second.end())
                return nullptr;
            id = s->second;
        }
        Look const* l = FindLook(id);
        return l && Key(l->kind, l->target) == key && Usable(p, *l) ? l : nullptr;
    }

    bool IsSlotDisplay(SlotKey key, uint32 display)
    {
        for (auto const& [id, l] : looks)
            if (l.display == display && Key(l.kind, l.target) == key)
                return true;
        return false;
    }

    void SetDisplay(Unit* u, uint32 display, float scale)
    {
        applying = true;
        u->SetDisplayId(display, u->GetNativeObjectScale() * scale);
        applying = false;
    }

    // the player a summon belongs to (also through a totem, for the Shaman elementals)
    Player* OwnerPlayer(Creature* c)
    {
        if (!c || !c->IsInWorld() || !c->IsSummon())
            return nullptr;
        Unit* owner = c->GetOwner();
        if (owner && !owner->IsPlayer() && owner->IsTotem())
            owner = owner->GetOwner();
        return owner ? owner->ToPlayer() : nullptr;
    }

    // slots that can change this summon, the most exact first
    std::vector<SlotKey> SummonSlots(Creature* c)
    {
        std::vector<SlotKey> out = { Key(KIND_CREATURE, EntryAlias(c->GetEntry())) };
        if (Pet* pet = c->ToPet())
            if (pet->getPetType() == HUNTER_PET)
                if (CreatureTemplate const* t = c->GetCreatureTemplate())
                    if (t->family)
                        out.push_back(Key(KIND_FAMILY, t->family));
        return out;
    }

    void ApplyToSummon(Creature* c)
    {
        if (!cfg.enable || !cfg.pets)
            return;
        Player* p = OwnerPlayer(c);
        if (!p)
            return;
        std::vector<SlotKey> const slots = SummonSlots(c);
        for (SlotKey key : slots)
            if (Look const* l = Chosen(p, key))
            {
                if (c->GetDisplayId() != l->display)
                    SetDisplay(c, l->display, l->scale);
                return;
            }
        // nothing chosen (any more): take a look of ours off again
        if (c->GetDisplayId() != c->GetNativeDisplayId())
            for (SlotKey key : slots)
                if (IsSlotDisplay(key, c->GetDisplayId()))
                {
                    applying = true;
                    c->RestoreDisplayId();
                    applying = false;
                    return;
                }
    }

    void ApplyToSummonSoon(Creature* c)
    {
        if (!cfg.enable || !cfg.pets || !c)
            return;
        c->m_Events.AddEventAtOffset([c]() { ApplyToSummon(c); }, 1ms);
    }

    uint32 ShapeshiftSpell(Player* p)
    {
        Unit::AuraEffectList const& list = p->GetAuraEffectsByType(SPELL_AURA_MOD_SHAPESHIFT);
        return list.empty() ? 0 : list.front()->GetId();
    }

    // put the chosen form look on (or take ours off when nothing is chosen any more)
    void ApplyForm(Player* p, bool takeOff)
    {
        if (!cfg.enable || !cfg.forms)
            return;
        ShapeshiftForm const form = p->GetShapeshiftForm();
        if (form == FORM_NONE)
            return;
        SlotKey const key = Key(KIND_FORM, FormAlias(uint32(form)));
        if (Look const* l = Chosen(p, key))
        {
            if (p->GetDisplayId() != l->display)
                SetDisplay(p, l->display, l->scale);
        }
        else if (takeOff && IsSlotDisplay(key, p->GetDisplayId()))
        {
            applying = true;
            p->RestoreDisplayId();
            applying = false;
        }
    }

    // everything of this player that a look can change
    void Refresh(Player* p, bool takeOff)
    {
        ApplyForm(p, takeOff);
        if (!cfg.enable || !cfg.pets)
            return;
        std::vector<Creature*> summons;
        for (Unit* u : p->m_Controlled)
            if (u && u->IsCreature())
                summons.push_back(u->ToCreature());
        for (uint8 slot = SUMMON_SLOT_TOTEM_FIRE; slot <= SUMMON_SLOT_TOTEM_AIR; ++slot)
            if (Creature* totem = p->GetMap()->GetCreature(p->m_SummonSlot[slot]))
                for (Unit* u : totem->m_Controlled)
                    if (u && u->IsCreature())
                        summons.push_back(u->ToCreature());
        for (Creature* c : summons)
            ApplyToSummon(c);
    }

    void SaveChoice(Player* p, Look const& l)
    {
        {
            std::lock_guard<std::mutex> guard(dataLock);
            choices[Guid(p)][Key(l.kind, l.target)] = l.id;
        }
        CharacterDatabase.Execute("REPLACE INTO `mod_temucraft_glyph_choice` (`guid`, `kind`, `target`, `look`) VALUES ({}, {}, {}, {})",
            Guid(p), l.kind, l.target, l.id);
    }

    void Choose(Player* p, Look const& l, bool tell)
    {
        SaveChoice(p, l);
        Refresh(p, false);
        if (tell)
            ChatHandler(p->GetSession()).PSendSysMessage(Say(p, T_USING, "Now using {} for {}."), l.name, l.slotName);
    }

    std::string SlotName(SlotKey key)
    {
        for (auto const& [id, l] : looks)
            if (Key(l.kind, l.target) == key)
                return l.slotName;
        return "?";
    }

    void ResetSlot(Player* p, uint8 kind, uint32 target, bool tell)
    {
        {
            std::lock_guard<std::mutex> guard(dataLock);
            if (auto c = choices.find(Guid(p)); c != choices.end())
                c->second.erase(Key(kind, target));
        }
        CharacterDatabase.Execute("DELETE FROM `mod_temucraft_glyph_choice` WHERE `guid` = {} AND `kind` = {} AND `target` = {}", Guid(p), kind, target);
        Refresh(p, true);
        if (tell)
            ChatHandler(p->GetSession()).PSendSysMessage(Say(p, T_SLOT_RESET, "{} is back to its default look."), SlotName(Key(kind, target)));
    }

    void ResetAll(Player* p, bool tell)
    {
        {
            std::lock_guard<std::mutex> guard(dataLock);
            choices.erase(Guid(p));
        }
        CharacterDatabase.Execute("DELETE FROM `mod_temucraft_glyph_choice` WHERE `guid` = {}", Guid(p));
        Refresh(p, true);
        if (tell)
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_ALL_RESET, "All your looks are back to default."));
    }

    bool HasChoice(Player* p, SlotKey key)
    {
        std::lock_guard<std::mutex> guard(dataLock);
        auto c = choices.find(Guid(p));
        return c != choices.end() && c->second.count(key);
    }

    // teach a look to the player's account; false if it already knew it
    bool Unlock(Player* p, Look const& l, bool announce)
    {
        {
            std::lock_guard<std::mutex> guard(dataLock);
            if (!unlocked[Account(p)].insert(l.id).second)
                return false;
        }
        CharacterDatabase.Execute("INSERT IGNORE INTO `mod_temucraft_account_collection` (`account`, `kind`, `id`) VALUES ({}, 9, {})", Account(p), l.id);
        ChatHandler handler(p->GetSession());
        if (announce && cfg.announce)
            handler.PSendSysMessage(Say(p, T_NEW, "|cff66ccffNew look:|r {} (.temucraft glyph to choose it)."), l.name);
        if (!Fits(p, l))
        {
            if (announce)
                handler.PSendSysMessage(Say(p, T_OTHER_CHAR, "{} is for another class or race; your other characters can use it."), l.name);
        }
        else if (cfg.autoApply && !HasChoice(p, Key(l.kind, l.target)))
            Choose(p, l, false);
        bool hasAddon;
        {
            std::lock_guard<std::mutex> guard(dataLock);
            hasAddon = withAddon.count(Guid(p));
        }
        if (hasAddon)
            TemucraftAddonSend(p, PREFIX, "NEW~" + std::to_string(l.id));
        return true;
    }

    // the slots this character has looks for: slot -> usable looks
    std::map<SlotKey, std::vector<Look const*>> MySlots(Player* p)
    {
        std::map<SlotKey, std::vector<Look const*>> out;
        for (auto const& [id, l] : looks)
            if (Usable(p, l))
                out[Key(l.kind, l.target)].push_back(&l);
        return out;
    }

    void MainMenu(Player* p)
    {
        ClearGossipMenuFor(p);
        auto const slots = MySlots(p);
        if (slots.empty())
        {
            CloseGossipMenuFor(p);
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_NONE, "No glyphs of look for this character yet. The glyph vendor beside the innkeeper of each capital sells them."));
            return;
        }
        for (auto const& [key, list] : slots)
        {
            Look const* chosen = Chosen(p, key);
            uint8 const kind = uint8(key >> 32);
            uint32 const target = uint32(key & 0xFFFFFFFF);
            AddGossipItemFor(p, GOSSIP_ICON_TABARD, Acore::StringFormat(Say(p, T_SLOT, "{}: {}"), list.front()->slotName,
                chosen ? chosen->name : std::string(Say(p, T_DEFAULT_WORD, "Default"))), SENDER_SLOT, kind * SLOT_CODE + target);
        }
        AddGossipItemFor(p, GOSSIP_ICON_CHAT, Say(p, T_RESET_ALL, "Use the default look for all"), SENDER_MAIN, ACTION_RESET_ALL);
        SendGossipMenuFor(p, DEFAULT_GOSSIP_MESSAGE, p->GetGUID());
    }

    void SlotMenu(Player* p, uint8 kind, uint32 target)
    {
        ClearGossipMenuFor(p);
        SlotKey const key = Key(kind, target);
        Look const* chosen = Chosen(p, key);
        AddGossipItemFor(p, chosen ? GOSSIP_ICON_CHAT : GOSSIP_ICON_DOT, Say(p, T_DEFAULT_LOOK, "Default look"), SENDER_DEFAULT, kind * SLOT_CODE + target);
        for (auto const& [id, l] : looks)
            if (Key(l.kind, l.target) == key && Usable(p, l))
                AddGossipItemFor(p, chosen == &l ? GOSSIP_ICON_DOT : GOSSIP_ICON_TABARD, l.name, SENDER_PICK, l.id);
        AddGossipItemFor(p, GOSSIP_ICON_CHAT, Say(p, T_BACK, "Back"), SENDER_MAIN, ACTION_MAIN);
        SendGossipMenuFor(p, DEFAULT_GOSSIP_MESSAGE, p->GetGUID());
    }

    void TryChoose(Player* p, uint32 lookId)
    {
        Look const* l = FindLook(lookId);
        if (!l)
        {
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_UNKNOWN, "Unknown glyph id."));
            return;
        }
        if (!Usable(p, *l))
        {
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_CANT_USE, "That glyph isn't known to your account, or isn't for this character."));
            return;
        }
        Choose(p, *l, true);
    }

    void MenuSelect(Player* p, uint32 sender, uint32 action)
    {
        switch (sender)
        {
            case SENDER_MAIN:
                if (action == ACTION_RESET_ALL)
                {
                    CloseGossipMenuFor(p);
                    ResetAll(p, true);
                    return;
                }
                MainMenu(p);
                break;
            case SENDER_SLOT:
                SlotMenu(p, uint8(action / SLOT_CODE), action % SLOT_CODE);
                break;
            case SENDER_DEFAULT:
                ResetSlot(p, uint8(action / SLOT_CODE), action % SLOT_CODE, true);
                SlotMenu(p, uint8(action / SLOT_CODE), action % SLOT_CODE);
                break;
            case SENDER_PICK:
                TryChoose(p, action);
                if (Look const* l = FindLook(action))
                    SlotMenu(p, l->kind, l->target);
                else
                    CloseGossipMenuFor(p);
                break;
        }
    }

    // ---------------------------------------------------------------- addon
    void SendList(Player* p)
    {
        auto const slots = MySlots(p);
        TemucraftAddonSend(p, PREFIX, "BEGIN~" + std::to_string(slots.size()));
        for (auto const& [key, list] : slots)
        {
            Look const* chosen = Chosen(p, key);
            uint8 const kind = uint8(key >> 32);
            uint32 const target = uint32(key & 0xFFFFFFFF);
            TemucraftAddonSend(p, PREFIX, Acore::StringFormat("SLOT~{}~{}~{}~{}", kind, target, chosen ? chosen->id : 0, TemucraftAddonClean(list.front()->slotName)));
            for (Look const* l : list)
                TemucraftAddonSend(p, PREFIX, Acore::StringFormat("LOOK~{}~{}~{}~{}", l->id, kind, target, TemucraftAddonClean(l->name)));
        }
        TemucraftAddonSend(p, PREFIX, "END");
    }

    void OpenMenu(Player* p)
    {
        bool hasAddon;
        {
            std::lock_guard<std::mutex> guard(dataLock);
            hasAddon = withAddon.count(Guid(p));
        }
        if (hasAddon)
            TemucraftAddonSend(p, PREFIX, "OPEN");
        else
            MainMenu(p);
    }

    // ---------------------------------------------------------------- Inscription at the vendor
    std::string ItemName(uint32 entry)
    {
        ItemTemplate const* t = sObjectMgr->GetItemTemplate(entry);
        return t ? t->Name1 : std::to_string(entry);
    }

    void InscribeMenu(Player* p, Creature* c)
    {
        ClearGossipMenuFor(p);
        uint32 const skill = p->GetSkillValue(SKILL_INSCRIPTION);
        uint32 shown = 0;
        for (auto const& [item, rec] : recipes)
        {
            if (skill < rec.skill)
                continue;
            std::string reagents;
            for (auto const& [reagent, count] : rec.reagents)
                if (reagent && count)
                    reagents += (reagents.empty() ? "" : ", ") + std::to_string(count) + " " + ItemName(reagent);
            AddGossipItemFor(p, GOSSIP_ICON_INTERACT_1, Acore::StringFormat(Say(p, T_RECIPE, "{} (skill {}): {}"), ItemName(item), rec.skill, reagents),
                INSCRIBE_SENDER, item);
            ++shown;
        }
        if (!shown)
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_NO_RECIPES, "No glyph here that your Inscription skill can write yet."));
        SendGossipMenuFor(p, cfg.vendorText, c->GetGUID());
    }

    void Inscribe(Player* p, Creature* c, uint32 item)
    {
        auto it = recipes.find(item);
        if (it == recipes.end() || !p->HasSkill(SKILL_INSCRIPTION) || p->GetSkillValue(SKILL_INSCRIPTION) < it->second.skill)
            return;
        Recipe const& rec = it->second;
        for (auto const& [reagent, count] : rec.reagents)
            if (reagent && count && !p->HasItemCount(reagent, count))
            {
                ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_NO_REAGENTS, "You don't have the reagents."));
                InscribeMenu(p, c);
                return;
            }
        ItemPosCountVec dest;
        if (p->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, item, 1) != EQUIP_ERR_OK)
        {
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_BAGS_FULL, "Your bags are full."));
            CloseGossipMenuFor(p);
            return;
        }
        for (auto const& [reagent, count] : rec.reagents)
            if (reagent && count)
                p->DestroyItemCount(reagent, count, true);
        if (Item* made = p->StoreNewItem(dest, item, true))
            p->SendNewItem(made, 1, true, true);
        if (cfg.inscriptionSkillUp && rec.grey > rec.skill)
        {
            uint32 const skill = p->GetSkillValue(SKILL_INSCRIPTION);
            if (skill < rec.grey)
                p->UpdateSkillPro(SKILL_INSCRIPTION, int32(1000 * (rec.grey - skill) / (rec.grey - rec.skill)), 1);
        }
        ChatHandler(p->GetSession()).PSendSysMessage(Say(p, T_WROTE, "You write {}."), ItemName(item));
        InscribeMenu(p, c);
    }

    void LoadCharacter(Player* p)
    {
        uint32 const account = Account(p);
        bool needAccount;
        {
            std::lock_guard<std::mutex> guard(dataLock);
            needAccount = !unlocked.count(account);
        }
        std::unordered_set<uint32> mine;
        if (needAccount)
            if (QueryResult r = CharacterDatabase.Query("SELECT `id` FROM `mod_temucraft_account_collection` WHERE `account` = {} AND `kind` = 9", account))
                do mine.insert(r->Fetch()[0].Get<uint32>()); while (r->NextRow());
        std::unordered_map<SlotKey, uint32> chosen;
        if (QueryResult r = CharacterDatabase.Query("SELECT `kind`, `target`, `look` FROM `mod_temucraft_glyph_choice` WHERE `guid` = {}", Guid(p)))
            do
            {
                Field* f = r->Fetch();
                chosen[Key(f[0].Get<uint8>(), f[1].Get<uint32>())] = f[2].Get<uint32>();
            } while (r->NextRow());
        std::lock_guard<std::mutex> guard(dataLock);
        if (needAccount)
            unlocked[account] = std::move(mine);
        choices[Guid(p)] = std::move(chosen);
    }
}

class TemucraftGlyphs_World : public WorldScript
{
public:
    TemucraftGlyphs_World() : WorldScript("TemucraftGlyphs_World", { WORLDHOOK_ON_AFTER_CONFIG_LOAD, WORLDHOOK_ON_STARTUP }) { }
    void OnAfterConfigLoad(bool /*reload*/) override { LoadSettings(); }
    void OnStartup() override
    {
        LoadLooks();
        AddShopItems();
    }
};

class TemucraftGlyphs_Player : public PlayerScript
{
public:
    TemucraftGlyphs_Player() : PlayerScript("TemucraftGlyphs_Player",
        { PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LOGOUT, PLAYERHOOK_ON_DELETE, PLAYERHOOK_ON_GOSSIP_SELECT,
          PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT }) { }

    void OnPlayerLogin(Player* p) override
    {
        LoadCharacter(p);
        if (cfg.enable)
            Refresh(p, false);
    }

    void OnPlayerLogout(Player* p) override
    {
        std::lock_guard<std::mutex> guard(dataLock);
        choices.erase(Guid(p));
        withAddon.erase(Guid(p));
    }

    void OnPlayerDelete(ObjectGuid guid, uint32 /*accountId*/) override
    {
        CharacterDatabase.Execute("DELETE FROM `mod_temucraft_glyph_choice` WHERE `guid` = {}", guid.GetCounter());
    }

    void OnPlayerGossipSelect(Player* p, uint32 menuId, uint32 sender, uint32 action) override
    {
        if (menuId == 0 && sender >= SENDER_MAIN && sender <= SENDER_DEFAULT && cfg.enable)
            MenuSelect(p, sender, action);
    }

    using PlayerScript::OnPlayerCanUseChat;
    bool OnPlayerCanUseChat(Player* p, uint32 type, uint32 language, std::string& msg, Player* receiver) override
    {
        std::string body;
        if (!TemucraftAddonParse(p, type, language, msg, receiver, PREFIX, body))
            return true;
        std::vector<std::string> f = TemucraftAddonFields(body);
        if (f.empty() || !cfg.enable)
            return false;
        if (f[0] == "HELLO" || f[0] == "LIST")
        {
            {
                std::lock_guard<std::mutex> guard(dataLock);
                withAddon.insert(Guid(p));
            }
            if (f[0] == "LIST")
                SendList(p);
        }
        else if (f[0] == "APPLY" && f.size() > 1)
        {
            TryChoose(p, uint32(std::strtoul(f[1].c_str(), nullptr, 10)));
            SendList(p);
        }
        else if (f[0] == "RESET" && f.size() > 2)
        {
            ResetSlot(p, uint8(std::strtoul(f[1].c_str(), nullptr, 10)), uint32(std::strtoul(f[2].c_str(), nullptr, 10)), true);
            SendList(p);
        }
        return false;
    }
};

// summons and pets get their look when they appear
class TemucraftGlyphs_Creatures : public AllCreatureScript
{
public:
    TemucraftGlyphs_Creatures() : AllCreatureScript("TemucraftGlyphs_Creatures") { }
    void OnCreatureAddWorld(Creature* c) override
    {
        // guardians and minions (a player's, or a totem's like the Shaman elementals); pets come through OnPetAddToWorld
        if (c && c->IsSummon() && !c->IsPet() && !c->GetOwnerGUID().IsEmpty())
            ApplyToSummonSoon(c);
    }
};

class TemucraftGlyphs_Pets : public PetScript
{
public:
    TemucraftGlyphs_Pets() : PetScript("TemucraftGlyphs_Pets", { PETHOOK_ON_PET_ADD_TO_WORLD }) { }
    void OnPetAddToWorld(Pet* pet) override { ApplyToSummonSoon(pet); }
};

// keep the look when the core puts the normal model back (forms, transforms ending, ...)
class TemucraftGlyphs_Unit : public UnitScript
{
public:
    TemucraftGlyphs_Unit() : UnitScript("TemucraftGlyphs_Unit", true, { UNITHOOK_ON_DISPLAYID_CHANGE }) { }
    void OnDisplayIdChange(Unit* unit, uint32 displayId) override
    {
        if (applying || !cfg.enable || !unit)
            return;
        if (Player* p = unit->ToPlayer())
        {
            if (!cfg.forms || !p->IsInWorld())
                return;
            ShapeshiftForm const form = p->GetShapeshiftForm();
            if (form == FORM_NONE)
                return;
            Look const* l = Chosen(p, Key(KIND_FORM, FormAlias(uint32(form))));
            if (!l || displayId == l->display)
                return;
            // only replace the form's own model (or a shop form glyph), never a costume or a transform
            if (displayId == p->GetModelForForm(form, ShapeshiftSpell(p)) || (cfg.beatShopFormGlyphs && shopFormDisplays.count(displayId)))
                SetDisplay(p, l->display, l->scale);
            return;
        }
        Creature* c = unit->ToCreature();
        if (!cfg.pets || !c || !c->IsSummon() || displayId != c->GetNativeDisplayId())
            return;
        ApplyToSummon(c);
    }
};

// using a glyph teaches its look to the account
class item_temucraft_glyph : public ItemScript
{
public:
    item_temucraft_glyph() : ItemScript("item_temucraft_glyph") { }
    bool OnUse(Player* p, Item* item, SpellCastTargets const& /*targets*/) override
    {
        if (!p || !item)
            return true;
        if (!cfg.enable)
        {
            ChatHandler(p->GetSession()).SendSysMessage(Say(p, T_OFF, "Glyphs of look are turned off."));
            return true;
        }
        auto it = byItem.find(item->GetEntry());
        Look const* l = it == byItem.end() ? nullptr : FindLook(it->second);
        if (!l)
            return true;
        if (!Unlock(p, *l, true))
        {
            ChatHandler(p->GetSession()).PSendSysMessage(Say(p, T_KNOWN, "Your account already knows {}."), l->name);
            return true;
        }
        p->DestroyItemCount(item->GetEntry(), 1, true);
        return true;
    }
};

class npc_temucraft_glyph_vendor : public CreatureScript
{
public:
    npc_temucraft_glyph_vendor() : CreatureScript("npc_temucraft_glyph_vendor") { }

    bool OnGossipHello(Player* p, Creature* c) override
    {
        ClearGossipMenuFor(p);
        if (c->IsQuestGiver())
            p->PrepareQuestMenu(c->GetGUID());
        if (c->IsVendor())
            AddGossipItemFor(p, GOSSIP_ICON_VENDOR, Say(p, T_V_BUY, "Show me your glyphs."), VENDOR_SENDER, V_BUY);
        if (cfg.enable)
            AddGossipItemFor(p, GOSSIP_ICON_TABARD, Say(p, T_V_LOOKS, "Change how my companions and forms look."), VENDOR_SENDER, V_LOOKS);
        if (cfg.enable && cfg.inscription && !recipes.empty() && p->HasSkill(SKILL_INSCRIPTION))
            AddGossipItemFor(p, GOSSIP_ICON_INTERACT_1, Say(p, T_V_INSCRIBE, "I am a scribe. Let me write a glyph."), VENDOR_SENDER, V_INSCRIBE);
        SendGossipMenuFor(p, cfg.vendorText, c->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* p, Creature* c, uint32 sender, uint32 action) override
    {
        if (sender == INSCRIBE_SENDER)
        {
            if (cfg.enable && cfg.inscription)
                Inscribe(p, c, action);
            return true;
        }
        switch (action)
        {
            case V_BUY:
                CloseGossipMenuFor(p);
                p->GetSession()->SendListInventory(c->GetGUID());
                break;
            case V_LOOKS:
                MainMenu(p);
                break;
            case V_INSCRIBE:
                InscribeMenu(p, c);
                break;
            default:
                CloseGossipMenuFor(p);
                break;
        }
        return true;
    }
};

class TemucraftGlyphs_Commands : public CommandScript
{
public:
    TemucraftGlyphs_Commands() : CommandScript("TemucraftGlyphs_Commands") { }

    ChatCommandTable GetCommands() const override
    {
        static ChatCommandTable sub =
        {
            { "",       HandleOpen,   101750, Console::No },
            { "menu",   HandleMenu,   101751, Console::No },
            { "list",   HandleList,   101752, Console::No },
            { "apply",  HandleApply,  101753, Console::No },
            { "reset",  HandleReset,  101754, Console::No },
            { "unlock", HandleUnlock, 101701,     Console::No },    // RBAC permission (data/sql/db-auth)
            { "reload", HandleReload, 101702,     Console::Yes },
        };
        static ChatCommandTable root = { { "temucraft glyph", sub } };
        return root;
    }

    static Player* Me(ChatHandler* handler)
    {
        Player* p = handler->GetPlayer();
        if (p && !cfg.enable)
        {
            handler->SendSysMessage(Say(p, T_OFF, "Glyphs of look are turned off."));
            return nullptr;
        }
        return p;
    }

    static bool HandleOpen(ChatHandler* handler)
    {
        if (Player* p = Me(handler))
            OpenMenu(p);
        return true;
    }

    static bool HandleMenu(ChatHandler* handler)
    {
        if (Player* p = Me(handler))
            MainMenu(p);
        return true;
    }

    // every look for this character's class and race: in use, known or not known
    static bool HandleList(ChatHandler* handler)
    {
        Player* p = Me(handler);
        if (!p)
            return true;
        handler->SendSysMessage(Say(p, T_LIST_HEAD, "Glyphs of look for this character:"));
        for (auto const& [id, l] : looks)
        {
            if (!Fits(p, l))
                continue;
            char const* state = Chosen(p, Key(l.kind, l.target)) == &l ? Say(p, T_IN_USE, "(in use)")
                : Unlocked(p, l.id) ? Say(p, T_IS_KNOWN, "(known)") : Say(p, T_NOT_KNOWN, "(not known)");
            handler->PSendSysMessage(Say(p, T_LIST_LINE, "[{}] {} - {} {}"), l.id, l.name, l.slotName, state);
        }
        return true;
    }

    static bool HandleApply(ChatHandler* handler, uint32 lookId)
    {
        if (Player* p = Me(handler))
            TryChoose(p, lookId);
        return true;
    }

    // .temucraft glyph reset: every slot back to default; .temucraft glyph reset <look>: the slot of that look
    static bool HandleReset(ChatHandler* handler, Optional<uint32> lookId)
    {
        Player* p = Me(handler);
        if (!p)
            return true;
        if (!lookId || !*lookId)
        {
            ResetAll(p, true);
            return true;
        }
        Look const* l = FindLook(*lookId);
        if (!l)
        {
            handler->SendSysMessage(Say(p, T_UNKNOWN, "Unknown glyph id."));
            return true;
        }
        ResetSlot(p, l->kind, l->target, true);
        return true;
    }

    // .temucraft glyph unlock <look>: teach a look to the selected player's account (0 = every look)
    static bool HandleUnlock(ChatHandler* handler, uint32 lookId)
    {
        Player* target = handler->getSelectedPlayerOrSelf();
        if (!target)
            return true;
        if (!lookId)
        {
            for (auto const& [id, l] : looks)
                Unlock(target, l, false);
            handler->PSendSysMessage(Say(target, T_GM_UNLOCKED_ALL, "Unlocked every look for {}."), target->GetName());
            return true;
        }
        Look const* l = FindLook(lookId);
        if (!l)
        {
            handler->SendSysMessage(Say(target, T_UNKNOWN, "Unknown glyph id."));
            return true;
        }
        Unlock(target, *l, true);
        handler->PSendSysMessage(Say(target, T_GM_UNLOCKED, "Unlocked {} for {}."), l->name, target->GetName());
        return true;
    }

    static bool HandleReload(ChatHandler* handler)
    {
        LoadLooks();
        AddShopItems();
        handler->PSendSysMessage("mod-temucraft-glyphs: {} looks, {} Inscription recipes.", looks.size(), recipes.size());
        return true;
    }
};

void AddTemucraftGlyphsScripts()
{
    new TemucraftGlyphs_World();
    new TemucraftGlyphs_Player();
    new TemucraftGlyphs_Creatures();
    new TemucraftGlyphs_Pets();
    new TemucraftGlyphs_Unit();
    new item_temucraft_glyph();
    new npc_temucraft_glyph_vendor();
    new TemucraftGlyphs_Commands();
}
