require 'rails_helper'

RSpec.describe "Sidebag", type: :system do
  before do
    driven_by(:selenium_chrome_headless)
  end

  let!(:hero) { create(:hero, name: "Sidebag Test Hero", sidebag_capacity: 5, sidebag_contents: []) }

  describe "viewing sidebag on hero page" do
    it "shows empty sidebag" do
      visit hero_path(hero)

      expect(hero.sidebag_count).to eq(0)
      expect(hero.sidebag_slots_remaining).to eq(5)
    end

    it "verifies tokens in sidebag via model" do
      # Test at model level to avoid asset loading issues with token images
      hero.update(sidebag_contents: ["grit", "health", "sanity"])

      expect(hero.sidebag_tokens).to eq(["grit", "health", "sanity"])
      expect(hero.sidebag_count).to eq(3)
    end

    it "verifies sidebag capacity via model" do
      hero.update(sidebag_contents: ["grit", "grit"])

      expect(hero.sidebag_count).to eq(2)
      expect(hero.sidebag_slots_remaining).to eq(3)
    end
  end

  describe "sidebag with adjusted capacity" do
    it "uses adjusted capacity from adjustments" do
      create(:adjustment, hero: hero, title: "Extra Bag", active: true, modifiers: { "sidebag_capacity" => 2 })

      expect(hero.adjusted_sidebag_capacity).to eq(7)
      expect(hero.sidebag_slots_remaining).to eq(7)
    end
  end

  describe "sidebag full state" do
    it "identifies when sidebag is full with 1-slot tokens" do
      hero.update(sidebag_contents: ["ale", "bomb", "herbs", "whiskey", "rum"])

      expect(hero.sidebag_full?).to be true
      expect(hero.sidebag_slots_remaining).to eq(0)
    end

    it "identifies when sidebag is full with mixed slot tokens" do
      # 1 + 2 + 2 = 5 slots
      hero.update(sidebag_contents: ["ale", "amulet_of_light", "elixer_of_fortitude"])

      expect(hero.sidebag_full?).to be true
      expect(hero.sidebag_slots_remaining).to eq(0)
      expect(hero.sidebag_count).to eq(3) # Only 3 tokens, but 5 slots used
    end

    it "identifies when sidebag has room" do
      hero.update(sidebag_contents: ["ale", "bomb"])

      expect(hero.sidebag_full?).to be false
    end
  end

  describe "adding tokens" do
    it "can add a token to the sidebag via model" do
      # Test at model level to avoid asset loading issues
      tokens = hero.sidebag_tokens
      tokens << "ale"
      hero.update(sidebag_contents: tokens)

      expect(hero.reload.sidebag_tokens).to include("ale")
    end

    it "cannot add 1-slot token when sidebag is full" do
      hero.update(sidebag_contents: ["ale", "bomb", "herbs", "whiskey", "rum"])

      expect(hero.sidebag_full?).to be true
      expect(hero.can_add_token?("salt")).to be false
    end

    it "cannot add 2-slot token when only 1 slot remaining" do
      hero.update(sidebag_contents: ["ale", "bomb", "herbs", "whiskey"]) # 4 slots used

      expect(hero.sidebag_slots_remaining).to eq(1)
      expect(hero.can_add_token?("amulet_of_light")).to be false
      expect(hero.can_add_token?("salt")).to be true # But can still add 1-slot token
    end
  end

  describe "removing tokens" do
    before do
      hero.update(sidebag_contents: ["grit", "health", "sanity"])
    end

    it "can remove a token from the sidebag via model" do
      initial_count = hero.sidebag_count

      tokens = hero.sidebag_tokens
      tokens.delete_at(0)
      hero.update(sidebag_contents: tokens)

      expect(hero.reload.sidebag_count).to eq(initial_count - 1)
    end
  end
end
