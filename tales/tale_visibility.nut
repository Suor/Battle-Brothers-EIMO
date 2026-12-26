// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_EIMO@.. mod_streamlined_ui mod_msu stdlib@dev
// needs: ui
// Streamlined UI keeps the inventory's slots when it's closed, what they show is to be redrawn

local function reopen(t) {
    if (::World.State.m.CharacterScreen.isVisible()) ::World.State.toggleCharacterScreen();
    return t.until(@() !::World.State.m.CharacterScreen.isVisible()
        && !::World.State.m.CharacterScreen.isAnimating());
}
local function shown(t) {
    return t.js("['favorite', 'for-sale', 'repair-profit'].map(function (n) {"
        + " return $('.character-screen .' + n + '-layer.display-block').length })");
}

test("icons follow the visibility", function (t) {
    local vis = ::EIMO.Mod.ModSettings.getSetting(::EIMO.VisibilityLevelID);
    local sword = ::new("scripts/items/weapons/noble_sword");
    sword.setCondition(1);
    sword.eimo_setFavorite(true);
    sword.eimo_setForSale(true);
    ::World.Assets.getStash().add(sword);

    local got = {};
    foreach (i, level in ["None", "Full", "Reduced", "None"]) {
        vis.set(level);
        yield reopen(t);
        ::World.State.toggleCharacterScreen();
        yield t.frames(30);
        got[i + " " + level] <- shown(t);
    }
    t.eq(got, {["0 None"] = [0, 0, 0], ["1 Full"] = [1, 1, 1], ["2 Reduced"] = [1, 1, 0],
        ["3 None"] = [0, 0, 0]});
});
