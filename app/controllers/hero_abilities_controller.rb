class HeroAbilitiesController < ApplicationController
  before_action :set_hero

  def create
    ability_id = params[:ability_id].to_i
    ability = @hero.ability_by_id(ability_id)

    if ability.nil?
      respond_to do |format|
        format.html { redirect_to @hero, alert: "Ability not found for this hero class." }
        format.turbo_stream { head :unprocessable_entity }
      end
      return
    end

    if @hero.add_ability(ability_id)
      respond_to do |format|
        format.html { redirect_to @hero, notice: "Ability '#{ability['name']}' acquired." }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to @hero, alert: "Could not add ability." }
        format.turbo_stream { head :unprocessable_entity }
      end
    end
  end

  def destroy
    ability_id = params[:id].to_i
    ability = @hero.ability_by_id(ability_id)
    name = ability&.dig('name') || 'Unknown'

    if @hero.remove_ability(ability_id)
      respond_to do |format|
        format.html { redirect_to @hero, notice: "Ability '#{name}' removed." }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_to @hero, alert: "Could not remove ability." }
        format.turbo_stream { head :unprocessable_entity }
      end
    end
  end

  private

  def set_hero
    @hero = Hero.find(params[:hero_id])
  end
end
