from work import *
from capstone import *
d=Cs(CS_ARCH_X86,CS_MODE_32)
p=src.pe
print([(s.Name,s.VirtualAddress,s.Misc_VirtualSize) for s in p.sections])
print([(e.name,e.address) for e in p.DIRECTORY_ENTRY_EXPORT.symbols][:40])
for i in d.disasm(p.get_data(0xe150,0x105),0x1000e150):print(f'{i.address:x}',i.mnemonic,i.op_str)
