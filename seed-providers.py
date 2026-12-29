import json, os, pathlib
home = pathlib.Path(os.environ["DATA_DIR"]) / "magpie-home"
cfg = home / ".config" / "magpie"
cfg.mkdir(parents=True, exist_ok=True)
f = cfg / "providers.json"
if f.exists() and json.loads(f.read_text()).get("providers"):
    print("providers exist, skip"); raise SystemExit
provs=[]
for pid,name,url,env in [
 ("modelscope","ModelScope","https://api-inference.modelscope.cn/v1","MODELSCOPE_KEY"),
 ("agnes-intl","Agnes国际","https://apihub.agnes-ai.com/v1","AGNES_INTL_KEY"),
 ("agnes-cn","Agnes国内","https://api.agnes-ai.cn/v1","AGNES_CN_KEY")]:
    k=os.environ.get(env,"")
    if k: provs.append({"id":pid,"name":name,"key":k,"chat":url})
f.write_text(json.dumps({"providers":provs,"nativeFetchCarried":True},ensure_ascii=False,indent=2))
print("seeded",[p["id"] for p in provs])
