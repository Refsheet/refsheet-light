module ColorSchemeHelper
  STYLE_CARD = {
    background: :cardBackground,
    color: :text
  }

  STYLE_BUTTON = {
    background: :primary,
    color: :textLignt
  }

  def character_style(character, style_keys)
    if character.color_scheme.present?
      style_keys.map { |k,v| "#{k}: #{character.color_scheme[v]};" }.join(' ')
    else ''
    end
  end
end
