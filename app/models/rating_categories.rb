# The scoring slots on a rating, and what they mean for each type of film.
# The database columns stay the same; a documentary just labels them differently.
# The "style" column is shown as Visuals (it was called Aesthetics before).
module RatingCategories
  FIELDS = %i[story acting dialog cinematography style soundtrack pacing originality characters impact enjoyment].freeze
  MAX_NA = 3

  # Every film has some impact, so it can't be marked N/A. A nil here means the
  # rating was made before the slider existed: shown as "not rated", left out of the score.
  ALWAYS_APPLIES = %i[impact].freeze

  def self.na_allowed?(field)
    !ALWAYS_APPLIES.include?(field.to_sym)
  end

  SETS = {
    "feature" => {
      name: "Feature",
      categories: {
        story:          ["Story",          "Plot, structure and how well it holds together"],
        acting:         ["Acting",         "Performances across the whole cast"],
        dialog:         ["Dialogue",       "Does the writing sound true and land?"],
        cinematography: ["Cinematography", "How it's shot: camera placement, movement, framing and lighting"],
        style:          ["Visuals",        "What's in front of the camera: the look, costume, sets and locations"],
        soundtrack:     ["Soundtrack",     "Score, songs and sound design"],
        pacing:         ["Pacing",         "Does it drag or rush?"],
        originality:    ["Originality",    "Fresh ideas, or seen it before?"],
        characters:     ["Characters",     "Do you care about them and believe them?"],
        impact:         ["Impact",         "Did it stay with you after the credits rolled?"],
        enjoyment:      ["Enjoyment",      "Simply, how much you enjoyed it"]
      }
    },
    "documentary" => {
      name: "Documentary",
      categories: {
        story:          ["Subject",             "How compelling is the topic itself?"],
        acting:         ["Storytelling",        "How well it is shaped into a narrative"],
        dialog:         ["Research & accuracy", "Does it feel thorough, fair and trustworthy?"],
        cinematography: ["Visuals",             "Footage, archive material and camera work"],
        style:          ["Balance",             "Does it show more than one side where it matters?"],
        soundtrack:     ["Sound & score",       "Music, narration and sound design"],
        pacing:         ["Pacing",              "Does it drag or rush?"],
        originality:    ["Insight",             "Did you learn something or see it differently?"],
        characters:     ["Access",              "How close it gets to the people involved"],
        impact:         ["Impact",              "How much it stayed with you afterwards"],
        enjoyment:      ["Enjoyment",           "Simply, how much you enjoyed it"]
      }
    }
  }.freeze

  TYPES = SETS.keys.freeze
  DOCUMENTARY_GENRE_ID = 99 # TMDB genre id for Documentary

  def self.for(film_type)
    SETS.fetch(film_type.to_s, SETS["feature"])[:categories]
  end
end
