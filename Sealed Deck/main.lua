SMODS.Atlas{
  key = 'dan_backs',
  path = 'Backs.png',
  px = 71, py = 95
}

------------------------------------------------------------------
-- SEALED DECK
------------------------------------------------------------------
-- For every rank, each card gets a different seal (one of each, shuffled per rank)
local function dj_deal_sealed_deck()
  local by_rank = {}
  for _, c in ipairs(G.playing_cards) do
    local r = c.base and c.base.value
    if r then
      by_rank[r] = by_rank[r] or {}
      table.insert(by_rank[r], c)
    end
  end

  -- Stable ordering so a given seed always deals the same deck
  local ranks = {}
  for r in pairs(by_rank) do ranks[#ranks + 1] = r end
  table.sort(ranks)

  for _, r in ipairs(ranks) do
    local cards = by_rank[r]
    table.sort(cards, function(a, b) return a.base.suit < b.base.suit end)
    local seals
    for i, c in ipairs(cards) do
      -- Fresh shuffle for every set of four, so no rank repeats a seal
      if (i - 1) % 4 == 0 then
        seals = { 'Gold', 'Red', 'Blue', 'Purple' }
        pseudoshuffle(seals, pseudoseed('dj_sealed_deck' .. r .. i))
      end
      c:set_seal(seals[(i - 1) % 4 + 1], true, true)
    end
  end
end

SMODS.Back{
  key = 'sealed',
  atlas = 'dan_backs',
  pos = { x = 0, y = 0 },
  config = { hands = -1, discards = -1, hand_size = -1 },
  loc_txt = { name = 'Sealed Deck',
    text = { '{C:blue}-1{} hand, {C:red}-1{} discard,',
             '{C:attention}-1{} hand size',
             'Every card has a {C:attention}Seal{}' } },
  apply = function(self, back)
    G.E_MANAGER:add_event(Event({
      func = function()
        dj_deal_sealed_deck()
        return true
      end
    }))
  end
}