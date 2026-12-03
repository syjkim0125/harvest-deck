extends RefCounted
## Browser jobs remain in JS. eval() in Godot 4.6.3 supports primitive values
## and Uint8Array -> PackedByteArray, but NOT ordinary JS objects.
## Never return a promise or plain object across this bridge.
class Job extends RefCounted:
	var id: String
	var status: String:
		get:
			return str(read_field("status","error"))
	var error: String:
		get:
			return str(read_field("error","missing browser job"))
	var data: Variant:
		get:
			return read_field("data","")
	func _init(job_id: String) -> void:
		id = job_id
	func read_field(field: String, fallback: Variant) -> Variant:
		if id.is_empty():
			return fallback
		return JavaScriptBridge.eval("window.__vcAssets?.["+JSON.stringify(id)+"]?.["+JSON.stringify(field)+"] ?? "+JSON.stringify(fallback),true)
	func cancel() -> void:
		if id.is_empty():
			return
		JavaScriptBridge.eval("(function(id){const j=window.__vcAssets?.[id];if(j){j.controller.abort();delete window.__vcAssets[id];}})("+JSON.stringify(id)+")",true)
		id = ""

static func request(relative: String, kind: String, timeout: float) -> Job:
	if not OS.has_feature("web"):
		return null
	var script := """(function(relative,kind,seconds){
		window.__vcAssets ||= Object.create(null);
		window.__vcAssetSerial = (window.__vcAssetSerial || 0) + 1;
		const id=String(window.__vcAssetSerial);
		const controller=new AbortController();
		const state={status:'pending',error:'',data:null,width:0,height:0,controller};
		window.__vcAssets[id]=state;
		const timer=setTimeout(()=>{
			if(state.status==='pending'){state.error='timeout';state.status='error';controller.abort();}
		},seconds*1000);
		fetch(new URL(relative,window.location.href),{signal:controller.signal})
		.then(r=>{if(!r.ok)throw Error('HTTP '+r.status);return kind==='text'?r.text():r.arrayBuffer();})
		.then(data=>{
			if(state.status!=='pending')return;
			if(kind==='text'){state.data=data;state.status='ready';return;}
			const bytes=new Uint8Array(data);
			if(!bytes.length||bytes.length>25165824)throw Error('compressed asset size');
			// Keep only compressed bytes. Primitive base64 is the cross-engine fallback.
			state.data=bytes;state.status='ready';
		}).catch(e=>{if(state.status==='pending'){state.error=String(e);state.status='error';}})
		.finally(()=>clearTimeout(timer));
		return id;
	})(%s,%s,%s)""" % [JSON.stringify(relative),JSON.stringify(kind),str(timeout)]
	var value: Variant = JavaScriptBridge.eval(script,true)
	if not value is String or value.is_empty():
		return null
	return Job.new(value)

static func take_image(job: Job) -> Image:
	if job == null or job.status != "ready":
		return null
	var bytes: Variant = job.data
	if not bytes is PackedByteArray:
		var encoded: Variant = JavaScriptBridge.eval("(function(id){const data=window.__vcAssets?.[id]?.data;if(!(data instanceof Uint8Array))return '';let s='';for(let i=0;i<data.length;i+=8192)s+=String.fromCharCode.apply(null,data.subarray(i,i+8192));return btoa(s);})("+JSON.stringify(job.id)+")",true)
		bytes = Marshalls.base64_to_raw(str(encoded))
	job.cancel()
	if not bytes is PackedByteArray or bytes.size() == 0:
		return null
	var image := Image.new()
	if image.load_webp_from_buffer(bytes) != OK:
		return null
	return image
