require "liquid"

def render(name, data)
  body = File.read("#{name}.html").split(/^---\s*$/, 3).fetch(2)
  Liquid::Template.parse(body).render!(data)
end

printable = render("quiz", "layout" => {"submission" => "Print your responses"})
abort "Missing print directions" unless printable.include?("Print your responses")
abort "Unexpected online form" if printable.include?("<form") || printable.include?("recaptcha/api")
online = render("quiz", "layout" => {"formprocessor" => "/collect"})
abort "Missing destination" unless online.include?('action="/collect"')
abort "Missing submit control" unless online.include?('id="quiz-submit" disabled') && online.include?("function enableSubmit()")

[[], [{"path" => "/service-worker.js"}]].each do |files|
  exercise = render("exercise", "site" => {"static_files" => files, "baseurl" => "/demo"})
  abort "Wrong worker registration" unless exercise.include?("serviceWorker.register('/demo/service-worker.js'") == !files.empty?
end

links = %w[first second third].map { |url| {"section" => {"zoomlink" => url}} }
syllabus = render("syllabus", "page" => {"info" => {"zoom" => {"links" => links}}})
abort "Incomplete meeting list" unless syllabus.scan("Zoom phone number list").size == links.size
