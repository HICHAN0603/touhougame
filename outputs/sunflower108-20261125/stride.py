from work import *
from capstone import *
import re,struct
p=src.pe;s=p.sections[0]; a=s.get_data();base=p.OPTIONAL_HEADER.ImageBase+s.VirtualAddress
d=Cs(CS_ARCH_X86,CS_MODE_32);d.skipdata=True
hits=[i for i in d.disasm(a,base) if i.mnemonic=='imul' and i.op_str.endswith(', 0xb')]
print([(hex(i.address),i.op_str) for i in hits])
for i in hits: 
 print('\n',hex(i.address))
 print('\n'.join(f'{j.address:x} {j.mnemonic} {j.op_str}' for j in d.disasm(p.get_data(i.address-p.OPTIONAL_HEADER.ImageBase,80),i.address)))
