"""Joins scene101A, B and C.luau into scene101.luau: all helpers first, then the shots. Run it after editing a part."""
import re
top,shots=[],[]
for x in "ABC":
    t=open(f"src/studio/scene101{x}.luau",encoding="utf-8").read().replace("\r\n","\n")
    assert t.isascii(),x
    i=t.index("\nscene["); h,b=t[:i+1],t[i+1:]
    assert h.count("local scene = {}\n")==1
    top.append(h.replace("local scene = {}\n",""))
    j=b.rindex("return scene"); assert not b[j+12:].strip(); shots.append(b[:j].rstrip()+"\n")
out="-- Episode 101, \"See you tomorrow\": the 52 shots (the format is explained in stage101.luau). Helpers ending in A belong to shots 1-18, B to 19-37, C to 38-52.\nlocal scene = {}\n"+"\n".join(top)+"\n"+"".join(shots)+"return scene\n"
n=[int(k) for k in re.findall(r"^scene\[(\d+)\]",out,re.M)]; assert n==list(range(1,53)),n
names=re.findall(r"^local (?:function )?([\w, ]+?)(?: =|\()",out[:out.index("\nscene[")],re.M); flat=[a.strip() for s in names for a in s.split(",")]
dup={a for a in flat if flat.count(a)>1}; print("names",len(flat),"twice:",dup)
open("src/studio/scene101.luau","w",encoding="utf-8",newline="\n").write(out); print(len(out.splitlines()),"lines")
