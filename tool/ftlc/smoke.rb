raise unless (1..100).sum == 5050
raise unless %w[a b].map(&:upcase) == %w[A B]
raise unless /ab+/.match("abb")[0] == "abb"
raise unless Thread.new { 6*7 }.value == 42
100.times { GC.start }
data = {numbers: (1..100).to_a, string: "ruby"}
raise unless Marshal.load(Marshal.dump(data)) == data
100.times do
  f = Fiber.new { Fiber.yield 20; 22 }
  raise unless f.resume + f.resume == 42
end
raise unless "hello".encode("UTF-16LE").bytes == [104,0,101,0,108,0,108,0,111,0]
require "erb"
raise unless ERB.new("<%= 6*7 %>").result == "42"
puts "smoke tests passed"
