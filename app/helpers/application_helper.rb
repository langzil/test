module ApplicationHelper
  def flash_class(key)
    case key.to_sym
    when :alert
      "bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4"
    when :notice
      "bg-blue-100 border border-blue-400 text-blue-700 px-4 py-3 rounded relative mb-4"
    when :success
      "bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded relative mb-4"
    else
      "bg-gray-100 border border-gray-400 text-gray-700 px-4 py-3 rounded relative mb-4"
    end
  end
end
