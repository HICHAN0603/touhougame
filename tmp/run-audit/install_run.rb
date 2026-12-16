require 'zlib'
require 'fileutils'
require 'digest'

path = 'Data/Scripts.rxdata'
before = File.binread(path)
scripts = Marshal.load(before)
changes = {78 => 'Scripts/Scene_Map.rb', 258 => 'Scripts/Map_Run.rb'}
changes.each do |index, source|
  original = File.binread('tmp/run-audit/%03d.rb' % index)
  raise "Script #{index} changed during work" unless Zlib::Inflate.inflate(scripts[index][2]) == original
  RubyVM::InstructionSequence.compile(File.read(source))
end
save_hashes = Dir['Save/*.rxdata'].sort.map { |f| [f, Digest::SHA256.file(f).hexdigest] }
backup = 'outputs/run-without-stamina-' + Time.now.strftime('%Y%m%d-%H%M%S')
FileUtils.mkdir_p(backup)
File.binwrite(backup + '/Scripts.before.rxdata', before)
changes.each do |index, source|
  File.binwrite(backup + '/%03d.before.rb' % index, Zlib::Inflate.inflate(scripts[index][2]))
  scripts[index][2] = Zlib::Deflate.deflate(File.binread(source))
end
scripts[258][1] = '行走与奔跑（无体力限制）'.b
# Keep script slot IDs, order and all save serialization untouched.
packed = Marshal.dump(scripts)
after = Marshal.load(packed)
original_scripts = Marshal.load(before)
raise 'Script count changed' unless after.size == original_scripts.size
after.each_with_index do |row, index|
  if changes.key?(index)
    raise 'Slot ID changed' unless row[0] == original_scripts[index][0]
    expected_name = index == 258 ? '行走与奔跑（无体力限制）'.b : original_scripts[index][1]
    raise 'Unexpected slot name' unless row[1] == expected_name
    raise 'Packed source mismatch' unless Zlib::Inflate.inflate(row[2]) == File.binread(changes[index])
  else
    raise "Unrelated slot #{index} changed" unless row == original_scripts[index]
  end
end
raise 'Concurrent script edit' unless File.binread(path) == before
File.binwrite(path + '.run-tmp', packed)
File.rename(path + '.run-tmp', path)
raise 'Installed data mismatch' unless File.binread(path) == packed
raise 'Save file changed' unless save_hashes.all? { |f, hash| Digest::SHA256.file(f).hexdigest == hash }
File.write(backup + '/verification.txt', "Changed slots: 78, 258\nAll other 271 slots unchanged.\n31 existing save files unchanged.\n")
puts "Installed; backup: #{backup}"
