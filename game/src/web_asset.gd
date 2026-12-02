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
		.then(r=>{if(!r.ok)throw Error('HTTP '+r.status);return kind==='text'?r.text():r.blob();})
		.then(async data=>{
			if(state.status!=='pending')return;
			if(kind==='text'){state.data=data;state.status='ready';return;}
			const bitmap=await createImageBitmap(data);
			try {
				if(state.status!=='pending')return;
				if(bitmap.width<=0||bitmap.height<=0||bitmap.width*bitmap.height>16777216)throw Error('image dimensions');
				const canvas=document.createElement('canvas');
				canvas.width=bitmap.width;canvas.height=bitmap.height;
				const ctx=canvas.getContext('2d',{willReadFrequently:true});
				if(!ctx)throw Error('no 2D context');
				ctx.drawImage(bitmap,0,0);
				state.width=bitmap.width;state.height=bitmap.height;
				state.data=new Uint8Array(ctx.getImageData(0,0,canvas.width,canvas.height).data.buffer);
				state.status='ready';
				canvas.width=0;canvas.height=0;
			} finally {bitmap.close();}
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
	var w := int(job.read_field("width",0))
	var h := int(job.read_field("height",0))
	if w<=0 or h<=0 or w*h>16777216:
		job.cancel()
		return null
	# GodotEval converts the actual Uint8Array directly, not a JavaScriptObject proxy.
	var bytes: Variant = job.data
	job.cancel()
	if not bytes is PackedByteArray or bytes.size() != w*h*4:
		return null
	return Image.create_from_data(w,h,false,Image.FORMAT_RGBA8,bytes)
