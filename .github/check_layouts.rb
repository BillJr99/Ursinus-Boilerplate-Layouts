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

default_credit = "Turning work in on time also earns credit of its own.  On-Time Submissions is a grade category worth 10% of your final grade.  Each assignment you turn in late takes 1 percentage point off that category, so ten late assignments use it up.  This is separate from the 10% per day that a late assignment loses on its own grade."
abort "Default credit changed" unless syllabus.include?(default_credit)
custom = render("syllabus", "page" => {"info" => {"on_time_participation_points" => 5}})
abort "Participation credit missing" unless custom.include?("part of Participation") && custom.include?("five late assignments use it up")
abort "Default leaked into participation" if custom.include?("a grade category worth 10%")

# Plain Liquid has no Jekyll filters. Check where the layout applies the base path.
module CoursePaths
  def relative_url(path)
    @context["site.baseurl"] + "/" + path.delete_prefix("/")
  end
end
Liquid::Template.register_filter(CoursePaths)

["", "/course"].each do |base|
  entries = ["/notes/", "labs/", "#office", "https://example.org/", "mailto:test@example.org"]
  items = entries.map { |url| {"link" => url, "title" => url} }
  page = {"permalink" => "/", "additional_links" => [{"name" => "Links", "items" => items}]}
  html = render("syllabus", "site" => {"baseurl" => base}, "page" => page)
  abort "Wrong course homepage" unless html.include?(%Q{Course Webpage:</strong> <a href="#{base}/">})
  entries.zip(["#{base}/notes/", "#{base}/labs/", *entries.drop(2)]).each do |label, href|
    abort "Wrong link for #{label}" unless html.include?(%Q{<a href="#{href}">#{label}</a>})
  end
end
