module SettingsHelper
  # Round avatar with the gold ring, or the first letter when there's no photo.
  # Only shows a saved photo, so a failed upload doesn't try to render.
  def settings_avatar(user, big: false)
    classes = ["settings-avatar", ("settings-avatar-big" if big)]
    if user.avatar.attached? && user.avatar.persisted?
      image_tag user.avatar, alt: "", class: classes, data: { avatar_preview_target: "image" }
    else
      content_tag :span, user.username.to_s.first&.upcase, class: classes + ["settings-initials"],
                         data: { avatar_preview_target: "image" }
    end
  end

  # Hide "Forgot password?" until the server can actually send email.
  def password_reset_available?
    Rails.configuration.x.mail_enabled
  end

  # Email error, or "Did you mean sam@gmail.com?" with a button that fixes the field.
  def email_field_feedback(user)
    if user.email_suggestion.present? && user.errors.include?(:email)
      content_tag(:span, class: "settings-error settings-suggest") do
        safe_join(["Did you mean ",
                   button_tag(user.email_suggestion, type: "button", class: "settings-suggest-btn",
                              data: { action: "email-suggest#use", email_suggest_value_param: user.email_suggestion }),
                   "?"])
      end
    else
      settings_field_error(user, :email)
    end
  end

  def settings_field_error(user, attribute)
    message = user.errors.full_messages_for(attribute).first
    content_tag(:span, message, class: "settings-error") if message
  end
end
