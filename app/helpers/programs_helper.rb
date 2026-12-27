module ProgramsHelper
  PROGRAM_ERROR_MESSAGES = {
    name: "番組名を入力してください",
    frequency_type: "頻度を選んでください",
    weekday: "曜日を選び直してください",
    week_of_month: "第何週は1〜5で入力してください"
  }.freeze

  def program_error_message(error)
    PROGRAM_ERROR_MESSAGES.fetch(error.attribute) { error.full_message }
  end
end
