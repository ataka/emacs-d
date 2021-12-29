#!/usr/bin/env ruby

def show_usage
  puts "usage: #{$0} <オリジナルの交ぜ書き辞書> [自分の交ぜ書き辞書]"
  puts "  第二引数を省略すると mazegaki.dic として扱う"
end

class Dic
  attr_reader :yomi

  def initialize (file)
    file = "mazegaki.dic" unless file
    @dic = open (file)
  end

  def step ()
    if !@dic.eof?
      line = @dic.gets.split (/ /e)
      @yomi  = line[0]
      @kanji = line[1]
    end
  end

  def eof? ()
    return @dic.eof?
  end

  def output ()
    puts "#{@yomi} #{@kanji}"
  end

  def kanji
    return @kanji.split(/\//e)
  end
end

def main
  org = Dic.new (ARGV[0]) # <オリジナルの交ぜ書き辞書> を開く
  new = Dic.new (ARGV[1]) # <自分の交ぜ書き辞書> を開く

  loop{
    org.step
    new.step

    # 新漢字 (「読み」がオリジナルの辞書には無い)
    while new.yomi != org.yomi
      while new.yomi < org.yomi
	new.output
	new.step
      end
      while new.yomi > org.yomi
	org.step
      end
    end

    # 新漢字 (同じ「読み」ならオリジナルにある)
    diff = new.kanji - org.kanji
    if diff.size > 0
      kanji = "/"
      diff.each {|k|
	kanji <<  k << "/"
      }
      puts "#{new.yomi} #{kanji}"
    end

    break if new.eof?
    if org.eof?
      new.output
      new.step
    end
  }
#  show_usage
end

main
